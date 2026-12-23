"""Build Foodie image rows locally. Upload only when explicitly requested."""

import argparse
import csv
import getpass
import http.client
import json
import re
from pathlib import Path
from uuid import UUID

ROOT = Path(__file__).resolve().parent
IMAGES = ROOT / "images" / "restaurants"
BUCKET = "restaurant_images"


def load_images():
    images = {}
    with (ROOT / "restaurant-images.csv").open(newline="") as stream:
        for row in csv.DictReader(stream):
            image = UUID(row["image_id"])
            if image in images or row["isCover"] not in {"0", "1"}:
                raise ValueError(f"Invalid image row for {image}")
            images[image] = (UUID(row["restaurant_id"]), row["isCover"] == "1")

    if not images or {p.stem for p in IMAGES.glob("*.webp")} != {str(i) for i in images}:
        raise ValueError("Photo files and restaurant-images.csv do not match.")
    for image in images:
        with (IMAGES / f"{image}.webp").open("rb") as photo:
            header = photo.read(12)
        if header[:4] != b"RIFF" or header[8:] != b"WEBP":
            raise ValueError(f"Invalid WebP for {image}")
    return images


def upload(host, images):
    key = getpass.getpass("Destination Supabase secret key (hidden): ").strip()
    if not key.startswith("sb_secret_"):
        raise ValueError("Expected a Supabase project secret key.")
    connection = http.client.HTTPSConnection(host, timeout=45)
    try:
        for image in images:
            path = f"/storage/v1/object/{BUCKET}/seed/{image}.webp"
            headers = {"apikey": key, "Content-Type": "image/webp"}
            connection.request("POST", path, (IMAGES / f"{image}.webp").read_bytes(), headers)
            response = connection.getresponse()
            body = response.read()
            if response.status in (400, 409) and json.loads(body).get("error") == "Duplicate":
                continue
            if not 200 <= response.status < 300:
                raise RuntimeError(f"Upload failed for {image} (HTTP {response.status})")
    finally:
        connection.close()


def make_sql(host, images):
    base = f"https://{host}/storage/v1/object/public/{BUCKET}/seed"
    values = [
        f"    ('{image}', '{restaurant}', '{base}/{image}.webp', {str(cover).lower()})"
        for image, (restaurant, cover) in images.items()
    ]
    return (
        'INSERT INTO public."Restaurant_Image" (image_id, restaurant_id, image_url, "isCover")\n'
        "VALUES\n" + ",\n".join(values) + "\nON CONFLICT (image_id) DO NOTHING;\n"
    )


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("project_ref", help="Destination project reference, without the domain")
    parser.add_argument("--upload", action="store_true", help="Upload photos before writing SQL")
    args = parser.parse_args()
    if not re.fullmatch("[a-z0-9]{20}", args.project_ref):
        parser.error("Expected a 20-character hosted Supabase project reference.")
    host = f"{args.project_ref}.supabase.co"
    images = load_images()
    if args.upload:
        print(f"Uploading {len(images)} images to {host}/{BUCKET}/seed")
        upload(host, images)
    output = ROOT / "restaurant-images.local.sql"
    output.write_text(make_sql(host, images), encoding="utf-8")
    print(f"Wrote {len(images)} rows to {output.name}.")
    if not args.upload:
        print("Local preview only. No images uploaded.")


if __name__ == "__main__":
    main()

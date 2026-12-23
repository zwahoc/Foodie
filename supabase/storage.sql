begin;
-- The client renders public image URLs. Use sample images only.
insert into storage.buckets (id, name, public, allowed_mime_types)
select b, b, true, array['image/jpeg','image/png','image/webp','image/heic','image/heif']
from unnest(array['user_images','post_images','restaurant_images','restaurant_approval_image']) b;

create policy foodie_avatars on storage.objects for all to authenticated
    using (bucket_id = 'user_images' and name = 'avatars/avatar_' || auth.uid()::text || '.png')
    with check (bucket_id = 'user_images' and name = 'avatars/avatar_' || auth.uid()::text || '.png');
create policy foodie_posts on storage.objects for insert to authenticated
    with check (bucket_id = 'post_images' and name like 'posts/%');
create policy foodie_suggestions on storage.objects for insert to authenticated
    with check (bucket_id = 'restaurant_approval_image' and name like 'approvals/%');
create policy foodie_restaurants on storage.objects for all to authenticated
    using (bucket_id = 'restaurant_images' and foodie_private.is_admin())
    with check (bucket_id = 'restaurant_images' and foodie_private.is_admin());
commit;

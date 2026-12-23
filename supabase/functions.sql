begin;
grant usage on schema foodie_private to authenticated;

create function foodie_private.is_admin() returns boolean
language sql stable security definer set search_path = '' as $$
    select exists (select from public."User" where "user_Id" = auth.uid() and role = 'admin');
$$;

-- Resolve membership without recursively applying the policies on shares and collections.
create function foodie_private.owns_collection(target uuid) returns boolean
language sql stable security definer set search_path = '' as $$
    select exists (select from public.collections
        where "collection_Id" = target and "user_Id" = auth.uid());
$$;

-- Preserve the client's RPC signature without exposing other accounts to anonymous callers.
create function public.check_email_exists(email_to_check text) returns boolean
language sql stable security invoker set search_path = '' as $$
    select coalesce(auth.uid() is not null and
        lower(auth.jwt()->>'email') = lower(trim(email_to_check)), false);
$$;
revoke all on function public.check_email_exists(text) from public;
grant execute on function public.check_email_exists(text) to anon, authenticated;

create function foodie_private.update_likes() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
    if tg_op = 'INSERT' then
        update public."Post" set "likeCount" = "likeCount" + 1 where "post_Id" = new."post_Id";
    else
        update public."Post" set "likeCount" = greatest(0, "likeCount" - 1)
        where "post_Id" = old."post_Id";
    end if;
    return null;
end;
$$;
create trigger on_like_change after insert or delete on public."Likes"
    for each row execute function foodie_private.update_likes();

create function foodie_private.check_report() returns trigger
language plpgsql set search_path = '' as $$
begin
    if exists (select from public."Post"
        where "post_Id" = new."post_Id" and "user_Id" = new."user_Id") then
        raise exception 'Users cannot report their own posts';
    end if;
    if exists (select from public."Comment"
        where "comment_Id" = new."comment_Id" and "user_Id" = new."user_Id") then
        raise exception 'Users cannot report their own comments';
    end if;
    return new;
end;
$$;
create trigger prevent_self_report before insert on public."Report"
    for each row execute function foodie_private.check_report();

-- An author can edit or archive a post, but only moderators decide approval and blocking.
create function foodie_private.protect_moderation() returns trigger
language plpgsql set search_path = '' as $$
begin
    if current_user = 'authenticated' and not foodie_private.is_admin() then
        if new."isBlocked" is distinct from old."isBlocked" then
            raise exception 'Moderator required';
        end if;
        if tg_table_name = 'Post' then
            if new."isPending" is distinct from old."isPending"
                or new.restaurant_approval_id is distinct from old.restaurant_approval_id then
                raise exception 'Moderator required';
            end if;
        end if;
    end if;
    return new;
end;
$$;
create trigger protect_post before update on public."Post"
    for each row execute function foodie_private.protect_moderation();
create trigger protect_comment before update on public."Comment"
    for each row execute function foodie_private.protect_moderation();

revoke all on all functions in schema foodie_private from public, anon, authenticated;
grant execute on function foodie_private.is_admin(), foodie_private.owns_collection(uuid)
    to authenticated;
commit;

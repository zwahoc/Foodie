begin;

-- The sign-up screen checks username availability before the user has a session.
grant select ("user_Id", username) on public."User" to anon;
create policy availability on public."User" for select to anon using (true);
grant select, insert, update ("user_Id", name, username, bio) on public."User" to authenticated;
create policy profiles on public."User" for select to authenticated using (true);
create policy register on public."User" for insert to authenticated
    with check ("user_Id" = auth.uid() and role = 'user');
create policy edit on public."User" for update to authenticated using ("user_Id" = auth.uid());

grant select, insert, update on public."UserImage" to authenticated;
create policy avatars on public."UserImage" for select to authenticated using (true);
create policy own_avatar on public."UserImage" for all to authenticated
    using ("user_Id" = auth.uid()) with check ("user_Id" = auth.uid() and image_id = auth.uid());

do $$
declare t text;
begin
    foreach t in array array['Restaurant','Cuisine','Restaurant_Cuisine','Restaurant_Image'] loop
        execute format('grant select, insert, update, delete on public.%I to authenticated', t);
        execute format('create policy catalogue on public.%I for select to authenticated using (true)', t);
        execute format('create policy manage on public.%I for all to authenticated
            using (foodie_private.is_admin())', t);
    end loop;
end;
$$;
grant select, insert, update on public."RestaurantApproval" to authenticated;
create policy suggest on public."RestaurantApproval" for insert to authenticated
    with check (submitted_by = auth.uid() and status = 0);
create policy submissions on public."RestaurantApproval" for select to authenticated
    using (submitted_by = auth.uid() or foodie_private.is_admin());
create policy review on public."RestaurantApproval" for update to authenticated
    using (foodie_private.is_admin());

grant select, insert, update (title, caption, "restaurant_Id", "isRemoved", visible_to_owner,
    "isPending", "isBlocked", restaurant_approval_id) on public."Post" to authenticated;
create policy feed on public."Post" for select to authenticated using (
    "user_Id" = auth.uid() or foodie_private.is_admin()
    or (not "isBlocked" and not "isPending" and not "isRemoved")
);
create policy publish on public."Post" for insert to authenticated with check (
    "user_Id" = auth.uid() and not "isBlocked" and "likeCount" = 0 and "saveCount" = 0
    and "isPending" = (restaurant_approval_id is not null)
    and (restaurant_approval_id is null or exists (
        select from public."RestaurantApproval" where "approval_Id" = restaurant_approval_id
        and submitted_by = auth.uid() and status = 0
    ))
);
create policy edit on public."Post" for update to authenticated
    using ("user_Id" = auth.uid() or foodie_private.is_admin());

grant select, insert, update (name) on public.hashtag to authenticated;
create policy tags on public.hashtag for select to authenticated using (true);
create policy add_tag on public.hashtag for insert to authenticated with check (true);
-- PostgREST upserts an existing name. Keep the stored spelling immutable.
create function foodie_private.keep_tag() returns trigger language plpgsql set search_path = '' as $$
begin
    if old.name <> new.name then raise exception 'Cannot rename a shared hashtag'; end if;
    return new;
end;
$$;
create trigger keep_tag before update on public.hashtag
    for each row execute function foodie_private.keep_tag();
create policy reuse_tag on public.hashtag for update to authenticated using (true);

grant select, insert, delete on public."Post_Image", public.post_hashtag, public."Likes" to authenticated;
create policy visible on public."Post_Image" for select to authenticated using (
    exists (select from public."Post" p where p."post_Id" = "Post_Image"."post_Id"));
create policy manage on public."Post_Image" for all to authenticated using (
    exists (select from public."Post" p where p."post_Id" = "Post_Image"."post_Id"
        and p."user_Id" = auth.uid()));
create policy visible on public.post_hashtag for select to authenticated using (
    exists (select from public."Post" p where p."post_Id" = post_hashtag."post_Id"));
create policy manage on public.post_hashtag for all to authenticated using (
    exists (select from public."Post" p where p."post_Id" = post_hashtag."post_Id"
        and p."user_Id" = auth.uid()));
create policy visible on public."Likes" for select to authenticated using (
    exists (select from public."Post" p where p."post_Id" = "Likes"."post_Id"));
create policy own_like on public."Likes" for all to authenticated
    using ("user_Id" = auth.uid()) with check ("user_Id" = auth.uid() and exists (
        select from public."Post" p where p."post_Id" = "Likes"."post_Id"));

grant select, insert, update (content, "isBlocked"), delete on public."Comment" to authenticated;
create policy visible on public."Comment" for select to authenticated using (
    foodie_private.is_admin() or (not "isBlocked" and exists (
        select from public."Post" p where p."post_Id" = "Comment"."post_Id")));
create policy comment_on_post on public."Comment" for insert to authenticated
    with check ("user_Id" = auth.uid() and not "isBlocked" and exists (
        select from public."Post" p where p."post_Id" = "Comment"."post_Id"));
create policy edit on public."Comment" for update to authenticated
    using (foodie_private.is_admin() or ("user_Id" = auth.uid() and not "isBlocked"));
create policy remove on public."Comment" for delete to authenticated using ("user_Id" = auth.uid());

grant select, insert, update (status) on public."Report" to authenticated;
create policy submit on public."Report" for insert to authenticated with check (
    "user_Id" = auth.uid() and status = 0 and (
        exists (select from public."Post" p where p."post_Id" = "Report"."post_Id")
        or exists (select from public."Comment" c where c."comment_Id" = "Report"."comment_Id")
    ));
create policy reports on public."Report" for select to authenticated
    using ("user_Id" = auth.uid() or foodie_private.is_admin());
create policy moderation on public."Report" for update to authenticated using (foodie_private.is_admin());

grant select, insert, update, delete on public.collections, public.collections_item,
    public.collections_shares, public.swipe_history, public."Follower" to authenticated;
create policy own on public.collections for all to authenticated using ("user_Id" = auth.uid());
create policy shared on public.collections for select to authenticated using (
    is_public or exists (select from public.collections_shares s
        where s."collection_Id" = collections."collection_Id" and s.share_with_id = auth.uid()));
create policy manage on public.collections_shares for all to authenticated
    using (foodie_private.owns_collection("collection_Id"));
create policy received on public.collections_shares for select to authenticated
    using (share_with_id = auth.uid());
create policy manage on public.collections_item for all to authenticated
    using (foodie_private.owns_collection("collection_Id"));
create policy visible on public.collections_item for select to authenticated using (
    exists (select from public.collections c where c."collection_Id" = collections_item."collection_Id"));
create policy own on public.swipe_history for all to authenticated using (user_id = auth.uid());
create policy connections on public."Follower" for select to authenticated using (true);
create policy follow on public."Follower" for all to authenticated using ("follower_Id" = auth.uid());

grant select, insert, update ("isRead") on public."Notification" to authenticated;
create policy inbox on public."Notification" for select to authenticated using (user_id = auth.uid());
create policy mark_read on public."Notification" for update to authenticated using (user_id = auth.uid());
create policy send on public."Notification" for insert to authenticated with check (sender_id = auth.uid());

-- Reply and Notification_Settings have no active client operations. Keep them closed.
commit;

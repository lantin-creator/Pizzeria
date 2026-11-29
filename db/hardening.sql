revoke execute on function public.checkout_order(uuid, text, text) from public, anon, authenticated;
revoke execute on function public.topup_wallet(uuid, integer)      from public, anon, authenticated;
revoke execute on function public.promo_discount(uuid, text, integer) from public, anon, authenticated;

update storage.buckets
set file_size_limit = 2097152,                                   
    allowed_mime_types = array['image/jpeg', 'image/png', 'image/webp']
where id = 'avatars';
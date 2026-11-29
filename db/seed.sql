BEGIN;

INSERT INTO public.products
    (id, slug, name, category, image, is_popular, is_active)
VALUES
    (1, 'pepperoni', 'Пицца пепперони', 'pizza', 'pepperoni-pizza.png', true, true),
    (2, 'four-cheese', 'Пицца 4 сыра', 'pizza', '4 Cheese Pizza.png', true, true),
    (3, 'hawaiian', 'Пицца гавайская', 'pizza', 'Hawaiian pizza.png', true, true),
    (4, 'fries', 'Картошка фри', 'snacks', 'french fries.png', false, true),
    (5, 'nuggets', 'Наггетсы', 'snacks', 'Nuggets.png', false, true),
    (6, 'onion-rings', 'Луковые кольца', 'snacks', 'Onion rings.png', false, true),
    (7, 'cola', 'Кола', 'drinks', 'cola.png', false, true),
    (8, 'fanta', 'Фанта', 'drinks', 'Fanta.png', false, true),
    (9, 'sprite', 'Спрайт', 'drinks', 'sprite.png', false, true),
    (10, 'ice-cream', 'Мороженое', 'desserts', 'ice cream.png', false, true),
    (11, 'tiramisu', 'Тирамису', 'desserts', 'tiramisu.png', false, true),
    (12, 'snickers-cheesecake', 'Чизкейк "Сникерс"', 'desserts', 'Snickers Cheesecake.png', false, true),
    (13, 'sauce-cheese', 'Соус "Сырный"', 'sauces', 'cheese sauce.png', false, true),
    (14, 'sauce-bbq', 'Соус "BBQ"', 'sauces', 'BBQ sauce.png', false, true),
    (15, 'sauce-1000', 'Соус "1000 Островов"', 'sauces', 'Thousand Island Sauce.png', false, true),
    (16, 'combo-pepperoni-cheese', 'Пеперони + Сырный', 'combo', 'cheese sauce.png,pepperoni-pizza.png', false, true),
    (17, 'combo-hawaiian-bbq', 'Гавайская + BBQ', 'combo', 'BBQ sauce.png,Hawaiian pizza.png', false, true),
    (18, 'combo-4cheese-1000', '4 сыра + 1000 Островов', 'combo', 'Thousand Island Sauce.png,4 Cheese Pizza.png', false, true)
ON CONFLICT (id) DO UPDATE SET
    slug = EXCLUDED.slug,
    name = EXCLUDED.name,
    category = EXCLUDED.category,
    image = EXCLUDED.image,
    is_popular = EXCLUDED.is_popular,
    is_active = EXCLUDED.is_active;

INSERT INTO public.product_variants
    (id, product_id, label, price)
VALUES
    (1, 11, '1 порция', 430),
    (2, 17, 'Комбо', 500),
    (3, 12, '1 порция', 680),
    (4, 10, '1 порция', 300),
    (5, 18, 'Комбо', 600),
    (6, 2, '30 см', 480),
    (7, 15, '1 порция', 80),
    (8, 13, '1 порция', 80),
    (9, 5, '1 порция', 75),
    (10, 8, '500 мл', 130),
    (11, 6, '1 порция', 150),
    (12, 16, 'Комбо', 450),
    (13, 4, '1 порция', 100),
    (14, 1, '30 см', 400),
    (15, 3, '30 см', 600),
    (16, 14, '1 порция', 65),
    (17, 9, '500 мл', 180),
    (18, 7, '500 мл', 150)
ON CONFLICT (id) DO UPDATE SET
    product_id = EXCLUDED.product_id,
    label = EXCLUDED.label,
    price = EXCLUDED.price;

INSERT INTO public.promo_codes
    (id, code, kind, value, min_total, max_uses, per_user_limit, expires_at, is_active)
VALUES
    (1, 'WELCOME10', 'PERCENT', 10, 0, NULL, 1, NULL, true),
    (2, 'PIZZA100', 'FIXED', 100, 500, NULL, 1, NULL, true)
ON CONFLICT (id) DO UPDATE SET
    code = EXCLUDED.code,
    kind = EXCLUDED.kind,
    value = EXCLUDED.value,
    min_total = EXCLUDED.min_total,
    max_uses = EXCLUDED.max_uses,
    per_user_limit = EXCLUDED.per_user_limit,
    expires_at = EXCLUDED.expires_at,
    is_active = EXCLUDED.is_active;

SELECT setval(
    pg_get_serial_sequence('public.products', 'id'),
    COALESCE((SELECT MAX(id) FROM public.products), 1),
    EXISTS (SELECT 1 FROM public.products)
);

SELECT setval(
    pg_get_serial_sequence('public.product_variants', 'id'),
    COALESCE((SELECT MAX(id) FROM public.product_variants), 1),
    EXISTS (SELECT 1 FROM public.product_variants)
);

SELECT setval(
    pg_get_serial_sequence('public.promo_codes', 'id'),
    COALESCE((SELECT MAX(id) FROM public.promo_codes), 1),
    EXISTS (SELECT 1 FROM public.promo_codes)
);

COMMIT;

UPDATE product
SET thumbnail_url = NULL
WHERE thumbnail_url LIKE '/img/laptops/%';

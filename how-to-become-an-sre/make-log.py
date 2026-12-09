# Builds access.log: a fictional acme-app access log (800 requests, 3 server errors).
import random
random.seed(42)
paths = ["/api/orders", "/api/orders/42", "/api/cart", "/login", "/health", "/static/app.js"]
errors = {211: 503, 487: 500, 702: 502}
with open("access.log", "w") as f:
    for i in range(800):
        ip = f"192.0.2.{random.randint(10, 60)}"
        path = random.choice(paths)
        code = errors.get(i, random.choice([200, 200, 200, 200, 200, 304, 404]))
        size = random.randint(200, 9000)
        mm, ss = divmod(i * 4, 60)
        f.write(f'{ip} - - [07/Dec/2026:10:{mm % 60:02d}:{ss:02d} +0000] "GET {path} HTTP/1.1" {code} {size}\n')

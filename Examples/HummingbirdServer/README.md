# Hummingbird example

A small Hummingbird 2 server that renders Liquid templates from [`Templates`](Templates) with `LiquidHummingbird`: a layout, a list page, a detail page and a 404 page.

```sh
cd Examples/HummingbirdServer
swift run LiquidHummingbirdExample   # 127.0.0.1:8080, set LIQUIDHUMMINGBIRD_PORT to change
curl localhost:8080/
curl localhost:8080/products/2
```

Run it from this directory, or point `LIQUIDHUMMINGBIRD_TEMPLATES` at the template directory.

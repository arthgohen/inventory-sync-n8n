# Webhook Security (HMAC)

Shopify:
- Header: X-Shopify-Hmac-Sha256
- Compute: base64(hmac_sha256(SHOPIFY_API_SECRET, raw_body))

WooCommerce:
- Use Webhook Secret (set in WC) and validate with sha256 HMAC of raw body, header: X-Wc-Webhook-Signature (base64)

The provided n8n workflows perform this in a Code node and reject invalid signatures (HTTP 401).

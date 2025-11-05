# Inventory Sync Automation (n8n + MySQL + Redis + Traefik + Telegram)

This stack provides **two-way** inventory sync between **Shopify** and **WooCommerce**, with toggleable one-way modes, secure webhooks (HMAC), Telegram alerts with inline buttons, state tracking in MySQL, rollback support, and DLQ monitoring.

## What’s inside
- `docker-compose.yml` — n8n + MySQL + Redis + Traefik (HTTPS via Let's Encrypt)
- `n8n/workflows/*.json` — prebuilt workflows:
  - `shopify_webhook_to_wc.json` — Shopify → WooCommerce
  - `woocommerce_webhook_to_shopify.json` — WooCommerce → Shopify
  - `reconcile_cron.json` — periodic diff + DLQ monitor
  - `rollback_processor.json` — rollback handler
- `sql/schema.sql` — tables: `inventory_state`, `sync_logs`, `rollback_queue`, `dlq`
- `scripts/telegram_commands.txt` — BotFather command set
- `scripts/webhook_hmac.md` — HMAC docs

## Quickstart
1) Copy `.env.sample` to `.env` and fill values (domain, tokens, keys).
2) Bring up the stack:
```bash
docker compose --env-file .env up -d
```
3) Initialize DB (auto-applied by MySQL init scripts).

4) Open n8n at `https://$N8N_HOST` (Basic Auth from `.env`).  
   In **Credentials**, create:
   - **MySQL** with host `mysql`, DB `${MYSQL_DATABASE}`, user `${MYSQL_USER}`.
   - **Telegram** Bot token `${TELEGRAM_BOT_TOKEN}`.
   - **WooCommerce HTTP Basic** using `${WC_CONSUMER_KEY}` / `${WC_CONSUMER_SECRET}`.

5) Import the workflows from `n8n/workflows/` (or place them in `/workflows`—already mounted read-only). Activate them.

## Webhook endpoints
- Shopify → n8n: `POST https://$N8N_HOST/webhook/shopify/inventory`
  - Set topic: `inventory_levels/update` (or product update with inventory).  
  - Secret: use the value in `.env SHOPIFY_API_SECRET`.
- WooCommerce → n8n: `POST https://$N8N_HOST/webhook/woocommerce/inventory`
  - In WooCommerce **Webhooks**, set delivery URL to above and Secret = `${WC_CONSUMER_SECRET}`.

## Feature toggles
- `.env` flags:
  - `SYNC_ENABLE_SHOPIFY_TO_WC=true|false`
  - `SYNC_ENABLE_WC_TO_SHOPIFY=true|false`

(You can add a simple IF node at the start of each workflow checking `$env.SYNC_ENABLE_SHOPIFY_TO_WC` or `$env.SYNC_ENABLE_WC_TO_SHOPIFY` to short-circuit.)

## Telegram
- Use `scripts/telegram_commands.txt` with BotFather (`/setcommands`).
- The workflows send **rich inline buttons** (View/Retry/Rollback). Wire callbacks to additional webhook(s) if you want interactive control.

## Rollback
- Failed or undesired updates can enqueue a row in `rollback_queue` with the inverse quantity.
- Trigger the rollback workflow via `POST https://$N8N_HOST/webhook/rollback` or wire it to a Telegram command.
- The rollback processor marks items processed after execution.

## Security
- Shopify and WooCommerce webhooks validated via **HMAC** in Code nodes (see `scripts/webhook_hmac.md`).
- n8n secured with **Basic Auth**, HTTPS via Traefik/Let's Encrypt.

## Notes
- Shopify inventory updates may require resolving `inventory_item_id` and `location_id`. Extend `woocommerce_webhook_to_shopify.json` to map SKU → inventory item ID via the Shopify Admin API (add a prior HTTP Request).
- WooCommerce batch stock API path (`/products/stock/batch`) requires WooCommerce 3.6+. Otherwise, call product updates individually.
- For production, set `N8N_ENCRYPTION_KEY` to a long random string and rotate tokens.

## To run it - run the following command in bash
cp .env.sample .env   # fill values (domain, keys, tokens)
docker compose --env-file .env up -d

# open: https://$N8N_HOST  (auth from .env)
# MySQL schema loads automatically from ./sql

Enjoy!
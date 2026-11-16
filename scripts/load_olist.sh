#!/usr/bin/env bash
# Load the Olist CSVs from data/olist/ into the "olist" schema.
# Usage: scripts/load_olist.sh            (DB_URL from .env)
#        DB_URL=postgresql://... scripts/load_olist.sh
# Refuses to run if olist is already loaded; FORCE=1 drops and reloads it.
set -euo pipefail
cd "$(dirname "$0")/.."

if [[ -z "${DB_URL:-}" && -f .env ]]; then
    DB_URL=$(grep -E '^DB_URL=' .env | cut -d= -f2- || true)
fi
: "${DB_URL:?DB_URL is not set (put it in .env)}"

DATA=data/olist
if [[ "${FORCE:-}" != 1 ]] && [[ $(psql "$DB_URL" -tA -c "SELECT to_regclass('olist.orders') IS NOT NULL") == t ]]; then
    echo "olist is already loaded. Rerun with FORCE=1 to drop and reload it." >&2
    exit 1
fi
psql "$DB_URL" -v ON_ERROR_STOP=1 -q -f sql/olist/01_schema.sql

# Parents before children, so the foreign keys hold.
load() {  # table file
    psql "$DB_URL" -v ON_ERROR_STOP=1 -q \
        -c "\copy olist.$1 FROM '$DATA/$2' WITH (FORMAT csv, HEADER true)"
    echo "  olist.$1: $(psql "$DB_URL" -tA -c "SELECT count(*) FROM olist.$1") rows"
}
load customers                         olist_customers_dataset.csv
load geolocation                       olist_geolocation_dataset.csv
load sellers                           olist_sellers_dataset.csv
load products                          olist_products_dataset.csv
load product_category_name_translation product_category_name_translation.csv
load orders                            olist_orders_dataset.csv
load order_items                       olist_order_items_dataset.csv
load order_payments                    olist_order_payments_dataset.csv
load order_reviews                     olist_order_reviews_dataset.csv

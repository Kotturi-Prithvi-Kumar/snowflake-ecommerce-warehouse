from pathlib import Path

import pandas as pd


DATA_DIR = Path(__file__).resolve().parents[1] / "data" / "raw"


def profile_csv(file_path: Path) -> dict:
    """Return basic data-quality statistics for a CSV file."""
    df = pd.read_csv(file_path, low_memory=False)

    return {
        "file": file_path.name,
        "rows": len(df),
        "columns": len(df.columns),
        "missing_values": int(df.isna().sum().sum()),
        "duplicate_rows": int(df.duplicated().sum()),
    }

def inspect_keys() -> None:
    """Inspect columns and candidate primary key uniqueness."""
    candidates = {
        "olist_customers_dataset.csv": "customer_id",
        "olist_orders_dataset.csv": "order_id",
        "olist_products_dataset.csv": "product_id",
        "olist_sellers_dataset.csv": "seller_id",
    }

    print("\nCOLUMN AND PRIMARY KEY INSPECTION")
    print("-" * 80)

    for filename, key in candidates.items():
        df = pd.read_csv(DATA_DIR / filename, low_memory=False)

        print(f"\n{filename}")
        print("Columns:", list(df.columns))
        print("Rows:", len(df))
        print(f"Unique {key}:", df[key].nunique(dropna=False))
        print(f"Null {key}:", df[key].isna().sum())
        print(f"Duplicate {key}:", df[key].duplicated().sum())

def validate_relationships() -> None:
    """Check whether order customer IDs exist in customers."""
    customers = pd.read_csv(
        DATA_DIR / "olist_customers_dataset.csv",
        usecols=["customer_id"],
    )

    orders = pd.read_csv(
        DATA_DIR / "olist_orders_dataset.csv",
        usecols=["order_id", "customer_id"],
    )

    missing_customers = ~orders["customer_id"].isin(
        customers["customer_id"]
    )

    print("\nFOREIGN KEY VALIDATION")
    print("-" * 60)
    print("Total orders:", len(orders))
    print("Orphan orders:", int(missing_customers.sum()))
    print(
        "Orders with null customer IDs:",
        int(orders["customer_id"].isna().sum()),
    )

def validate_remaining_relationships() -> None:
    """Validate foreign keys across transactional tables."""
    relationships = [
        (
            "olist_order_items_dataset.csv",
            "order_id",
            "olist_orders_dataset.csv",
            "order_id",
        ),
        (
            "olist_order_items_dataset.csv",
            "product_id",
            "olist_products_dataset.csv",
            "product_id",
        ),
        (
            "olist_order_items_dataset.csv",
            "seller_id",
            "olist_sellers_dataset.csv",
            "seller_id",
        ),
        (
            "olist_order_payments_dataset.csv",
            "order_id",
            "olist_orders_dataset.csv",
            "order_id",
        ),
        (
            "olist_order_reviews_dataset.csv",
            "order_id",
            "olist_orders_dataset.csv",
            "order_id",
        ),
    ]

    print("\nREMAINING FOREIGN KEY VALIDATION")
    print("-" * 80)

    for child_file, child_key, parent_file, parent_key in relationships:
        child = pd.read_csv(
            DATA_DIR / child_file,
            usecols=[child_key],
        )

        parent = pd.read_csv(
            DATA_DIR / parent_file,
            usecols=[parent_key],
        )

        orphan_count = (
            ~child[child_key].isin(parent[parent_key])
        ).sum()

        null_count = child[child_key].isna().sum()

        print(f"\n{child_file} -> {parent_file}")
        print(f"Total child rows: {len(child)}")
        print(f"Orphan records: {int(orphan_count)}")
        print(f"Null foreign keys: {int(null_count)}")

def main() -> None:
    csv_files = sorted(DATA_DIR.glob("*.csv"))

    if not csv_files:
        raise FileNotFoundError(
            f"No CSV files found in {DATA_DIR}"
        )

    results = [profile_csv(path) for path in csv_files]

    summary = pd.DataFrame(results)

    print("\nECOMMERCE DATASET PROFILE")
    print("-" * 80)
    print(summary.to_string(index=False))

    print("\nTOTAL RECORDS:", summary["rows"].sum())

    print("\nTOTAL RECORDS:", summary["rows"].sum())

    inspect_keys()

    validate_relationships()

    validate_remaining_relationships()


if __name__ == "__main__":
    main()
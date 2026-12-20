
import streamlit as st
import pandas as pd
from pathlib import Path

st.set_page_config(
    page_title="Retail Sales Intelligence",
    page_icon="📊",
    layout="wide"
)

DATA_DIR = Path(__file__).parent / "data"


@st.cache_data
def load_data(filename):
    df = pd.read_csv(DATA_DIR / filename)
    df.columns = df.columns.str.strip().str.lower()
    return df


monthly = load_data("monthly.csv")
regional = load_data("regional.csv")
products = load_data("products.csv")

monthly["month"] = pd.to_datetime(monthly["month"])

monthly = (
    monthly.groupby("month", as_index=False)["revenue"]
    .sum()
    .sort_values("month")
)

regional = (
    regional.groupby("region", as_index=False)["revenue"]
    .sum()
)

products = (
    products.groupby("product", as_index=False)["revenue"]
    .sum()
)

st.title("Retail Sales Intelligence Dashboard")

st.caption("Snowflake | dbt | Python | Streamlit")
st.caption("Dashboard based on exported Gold-layer data")

# Key performance indicators
col1, col2, col3 = st.columns(3)

col1.metric(
    "Total Revenue",
    f"${monthly['revenue'].sum():,.2f}"
)

col2.metric(
    "Total Regions",
    regional["region"].nunique()
)

col3.metric(
    "Total Products",
    products["product"].nunique()
)

st.divider()

# Monthly revenue
st.subheader("Monthly Revenue Trend")

st.line_chart(
    monthly,
    x="month",
    y="revenue"
)

# Regional and product performance
left, right = st.columns(2)

with left:
    st.subheader("Regional Sales Performance")

    st.bar_chart(
        regional,
        x="region",
        y="revenue"
    )

with right:
    st.subheader("Top 10 Products")

    top_products = products.nlargest(10, "revenue")

    st.bar_chart(
        top_products,
        x="product",
        y="revenue",
        horizontal=True
    )

st.divider()

# Pipeline validation metrics
st.subheader("Data Engineering Pipeline")

st.caption("Validated results recorded in the project README")

a, b, c, d = st.columns(4)

a.metric("Raw Sales Records", "23,515")
b.metric("Gold Sales Records", "23,502")
c.metric("Duplicate Deliveries", "10")
d.metric("Updated Transactions", "3")

with st.expander("Project Architecture"):
    st.markdown("""
    - Snowflake: Data ingestion and storage
    - Bronze: Source standardization
    - Silver: Deduplication and transformation
    - Gold: Facts, dimensions and reporting marts
    - dbt Snapshots: SCD Type 2 customer history
    - Streamlit: Business visualization
    """)

st.divider()

st.caption("Developed by Arka Kundu")
st.markdown("[GitHub Profile](https://github.com/Arka056)")

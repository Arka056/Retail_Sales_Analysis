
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

monthly.rename(
    columns={"sales_month": "month"},
    inplace=True
)
monthly["month"] = pd.to_datetime(monthly["month"])
monthly = monthly.sort_values("month")

# Header
st.title("Retail Sales Intelligence Dashboard")
st.caption("Snowflake | dbt | Python | Streamlit")
st.caption("Analytics based on exported Gold-layer data")

# Business KPIs
total_revenue = monthly["revenue"].sum()
total_profit = monthly["profit"].sum()
total_orders = monthly["total_orders"].sum()

profit_margin = (
    total_profit / total_revenue * 100
    if total_revenue != 0 else 0
)

st.subheader("Business Overview")

c1, c2, c3, c4 = st.columns(4)

c1.metric("Total Revenue", f"${total_revenue:,.2f}")
c2.metric("Total Profit", f"${total_profit:,.2f}")
c3.metric("Total Orders", f"{total_orders:,.0f}")
c4.metric("Profit Margin", f"{profit_margin:.2f}%")

st.divider()

# Monthly analytics
st.subheader("Monthly Sales Performance")

st.line_chart(
    monthly,
    x="month",
    y=["revenue", "profit"]
)

st.subheader("Monthly Order Volume")

st.bar_chart(
    monthly,
    x="month",
    y="total_orders"
)

st.divider()

# Regional analytics
st.subheader("Regional Performance")

left, right = st.columns(2)

with left:
    st.markdown("**Revenue and Profit by Region**")

    st.bar_chart(
        regional,
        x="region",
        y=["revenue", "profit"]
    )

with right:
    st.markdown("**Profit Margin by Region (%)**")

    st.bar_chart(
        regional,
        x="region",
        y="profit_margin_pct"
    )

st.divider()

# Category analytics
st.subheader("Product Category Performance")

category_sales = products.groupby(
    "category", as_index=False
)[["revenue", "profit"]].sum()

st.bar_chart(
    category_sales,
    x="category",
    y=["revenue", "profit"]
)

# Subcategory analytics
st.subheader("Product Subcategory Analysis")

categories = products["category"].dropna().unique().tolist()

selected_category = st.selectbox(
    "Select a product category",
    ["All"] + categories
)

filtered = products.copy()

if selected_category != "All":
    filtered = filtered[
        filtered["category"] == selected_category
    ]

subcategory_sales = filtered.groupby(
    "sub_category", as_index=False
)[["revenue", "profit"]].sum()

st.bar_chart(
    subcategory_sales,
    x="sub_category",
    y=["revenue", "profit"]
)

st.dataframe(
    subcategory_sales.sort_values(
        "revenue", ascending=False
    ),
    hide_index=True
)

st.divider()

# Data engineering validation
st.subheader("Data Pipeline Validation")

st.caption("Validated results recorded in the project README")

a, b, c, d = st.columns(4)

a.metric("Raw Sales Records", "23,515")
b.metric("Gold Sales Records", "23,502")
c.metric("Duplicate Deliveries", "10")
d.metric("Updated Transactions", "3")

st.subheader("Customer History - SCD Type 2")

x, y, z = st.columns(3)

x.metric("Current Versions", "793")
y.metric("Historical Versions", "5")
z.metric("Total Versions", "798")

with st.expander("Project Architecture"):
    st.markdown("""
    - **Snowflake:** Data ingestion and storage
    - **Bronze:** Source data standardization
    - **Silver:** Cleansing and incremental processing
    - **Gold:** Dimensional modelling and reporting
    - **dbt Snapshots:** SCD Type 2 implementation
    - **Streamlit:** Business intelligence dashboard
    """)

st.divider()

st.caption("Developed by Arka Kundu")
st.markdown("[GitHub Profile](https://github.com/Arka056)")

import pandas as pd


# 1. Load Clean Data


df = pd.read_csv(
    "clean_Sales_Data.csv"
)

df['InvoiceDate'] = pd.to_datetime(
    df['InvoiceDate']
)


# 2. Create Snapshot Date
# One day after latest transaction

snapshot_date = (
    df['InvoiceDate'].max()
    + pd.Timedelta(days=1)
)

print("Snapshot Date:", snapshot_date)


# 3. Calculate RFM Metrics


rfm = df.groupby('Customer_ID').agg({
    'InvoiceDate': lambda x:
        (snapshot_date - x.max()).days,

    'Invoice': 'nunique',

    'Revenue': 'sum'
})


# 4. Rename Columns


rfm.columns = [
    'Recency',
    'Frequency',
    'Monetary'
]

print("\nRFM Table:")
print(rfm.head())


# 5. Create RFM Scores

rfm['R_Score'] = pd.qcut(
    rfm['Recency'],
    5,
    labels=[5,4,3,2,1]
)

rfm['F_Score'] = pd.qcut(
    rfm['Frequency'].rank(method='first'),
    5,
    labels=[1,2,3,4,5]
)

rfm['M_Score'] = pd.qcut(
    rfm['Monetary'],
    5,
    labels=[1,2,3,4,5]
)

# 6. Create RFM Score


rfm['RFM_Score'] = (
    rfm['R_Score'].astype(str) +
    rfm['F_Score'].astype(str) +
    rfm['M_Score'].astype(str)
)


# 7. Customer Segmentation


def segment_customer(row):

    r = int(row['R_Score'])
    f = int(row['F_Score'])
    m = int(row['M_Score'])

    if r >= 4 and f >= 4 and m >= 4:
        return "Champions"

    elif r >= 4 and f >= 3:
        return "Loyal Customers"

    elif r >= 3 and f >= 2:
        return "Potential Loyalists"

    elif r <= 2 and f >= 3:
        return "At Risk"

    elif r <= 2 and f <= 2:
        return "Lost Customers"

    else:
        return "Others"

rfm['Segment'] = rfm.apply(
    segment_customer,
    axis=1
)

# 8. Segment Summary


print("\nCustomer Segments:")

print(
    rfm['Segment']
    .value_counts()
)


# 9. Revenue By Segment


print("\nRevenue By Segment:")

print(
    rfm.groupby('Segment')
       ['Monetary']
       .sum()
       .sort_values(ascending=False)
)


# 10. Reset Index
 

rfm.reset_index(
    inplace=True
)


# 11. Save Output


rfm.to_csv(
    "customer_segments.csv",
    index=False
)

print(
    "\ncustomer_segments.csv saved successfully."
)
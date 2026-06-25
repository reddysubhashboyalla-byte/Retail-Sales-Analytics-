import pandas as pd

# 1. Load Dataset

df = pd.read_excel("Online_Retail_II.xlsx")

print("Original Shape:", df.shape)

# 2. Rename Columns

df.columns = [
    col.strip().replace(" ", "_")
    for col in df.columns
]

# 3. Remove Duplicate Records

df = df.drop_duplicates()


# 4. Remove Missing Customer IDs


df = df.dropna(subset=['Customer_ID'])


# 5. Remove Cancelled Orders


df = df[
    ~df['Invoice'].astype(str).str.startswith('C')
]


# 6. Remove Negative Quantities

df = df[df['Quantity'] > 0]

# 7. Remove Negative Prices


df = df[df['Price'] > 0]

# 8. Convert Date Column


df['InvoiceDate'] = pd.to_datetime(
    df['InvoiceDate']
)


# 9. Create Revenue Column


df['Revenue'] = (
    df['Quantity'] *
    df['Price']
)


# 10. Check Missing Values


print("\nMissing Values:")
print(df.isnull().sum())


# 11. Final Dataset Info


print("\nFinal Shape:", df.shape)


# 12. Save Clean Dataset


df.to_csv(
    "clean_Sales_Data.csv",
    index=False
)

print("\nClean dataset saved successfully.")
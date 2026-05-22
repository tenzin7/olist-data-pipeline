from fastapi import FastAPI
from fastapi.responses import Response
import pandas as pd

app = FastAPI()

DATA_DIR = "olist_dataset"

@app.get("/orders")
def get_orders():
    df = pd.read_csv(f"{DATA_DIR}/olist_orders_dataset.csv")
    return Response(content=df.to_json(orient="records"), media_type="application/json")

@app.get("/order_items")
def get_order_items():
    df = pd.read_csv(f"{DATA_DIR}/olist_order_items_dataset.csv")
    return Response(content=df.to_json(orient="records"), media_type="application/json")

@app.get("/customers")
def get_customers():
    df = pd.read_csv(f"{DATA_DIR}/olist_customers_dataset.csv")
    return Response(content=df.to_json(orient="records"), media_type="application/json")

@app.get("/products")
def get_products():
    df = pd.read_csv(f"{DATA_DIR}/olist_products_dataset.csv")
    return Response(content=df.to_json(orient="records"), media_type="application/json")

@app.get("/reviews")
def get_reviews():
    df = pd.read_csv(f"{DATA_DIR}/olist_order_reviews_dataset.csv")
    return Response(content=df.to_json(orient="records"), media_type="application/json")

@app.get("/category_translation")
def get_category_translation():
    df = pd.read_csv(f"{DATA_DIR}/product_category_name_translation.csv", encoding="utf-8-sig")
    return Response(content=df.to_json(orient="records"), media_type="application/json")

@app.get("/sellers")
def get_reviews():
    df = pd.read_csv(f"{DATA_DIR}/olist_sellers_dataset.csv")
    return Response(content=df.to_json(orient="records"), media_type="application/json")
import os
import json
import azure.functions as func
from azure.cosmos import CosmosClient

app = func.FunctionApp(http_auth_level=func.AuthLevel.ANONYMOUS)


@app.route(route="visitors", methods=["GET"])
def get_visitors(req: func.HttpRequest) -> func.HttpResponse:
    uri = os.environ["COSMOS_URI"]
    key = os.environ["COSMOS_KEY"]

    client = CosmosClient(uri, credential=key)
    container = client.get_database_client("resume").get_container_client("counter")

    item = container.read_item(item="visitors", partition_key="visitors")
    item["count"] += 1
    container.upsert_item(item)

    return func.HttpResponse(
        json.dumps({"count": item["count"]}),
        mimetype="application/json",
    )
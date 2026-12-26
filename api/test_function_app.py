import json
from unittest.mock import patch

import azure.functions as func
import function_app


def _run_visit(monkeypatch, stored_count):
    monkeypatch.setenv("COSMOS_URI", "https://test.documents.azure.com:443/")
    monkeypatch.setenv("COSMOS_KEY", "dummy-key")

    with patch("function_app.CosmosClient") as mock_client:
        container = (
            mock_client.return_value
            .get_database_client.return_value
            .get_container_client.return_value
        )
        container.read_item.return_value = {"id": "visitors", "count": stored_count}

        req = func.HttpRequest(method="GET", url="/api/visitors", body=None)
        response = function_app.get_visitors(req)

    return response, container


def test_first_visit_returns_one(monkeypatch):
    response, container = _run_visit(monkeypatch, stored_count=0)

    assert json.loads(response.get_body())["count"] == 1
    container.upsert_item.assert_called_once()


def test_returning_visitor_increments_count(monkeypatch):
    response, container = _run_visit(monkeypatch, stored_count=41)

    assert json.loads(response.get_body())["count"] == 42
    container.upsert_item.assert_called_once()
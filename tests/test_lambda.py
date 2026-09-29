import json
from unittest.mock import MagicMock, patch

from src.lambda_handler import handler


@patch("src.lambda_handler.s3_client")
@patch("src.lambda_handler.bedrock_client")
def test_lambda_s3_event_trigger(mock_bedrock, mock_s3):
    # Mock S3 response
    mock_s3.get_object.return_value = {
        "Body": MagicMock(
            read=lambda: b"Enterprise Q3 Financial Disclosures and Audit Policies."
        )
    }

    # Mock Bedrock response (1024-dim embedding)
    mock_bedrock.invoke_model.return_value = {
        "body": MagicMock(read=lambda: json.dumps({"embedding": [0.05] * 1024}))
    }

    fake_s3_event = {
        "Records": [
            {
                "s3": {
                    "bucket": {"name": "test-ai-docs-bucket"},
                    "object": {"key": "annual_report.txt", "size": 1500},
                }
            }
        ]
    }

    response = handler(fake_s3_event, None)
    assert response["statusCode"] == 200

    data = json.loads(response["body"])
    assert data["message"] == "Ingestion successful"
    assert data["processed"][0]["file"] == "annual_report.txt"
    assert data["processed"][0]["embedding_dimension"] == 1024

# P4: Enterprise AI Platform on AWS (Terraform IaC)

[![P4 AWS Platform CI Pipeline](https://github.com/Umanagalla27/p4-aws-ai-platform/actions/workflows/ci.yml/badge.svg)](https://github.com/Umanagalla27/p4-aws-ai-platform/actions)
![Terraform](https://img.shields.io/badge/IaC-Terraform_1.5+-7B42BC.svg?logo=terraform&logoColor=white)
![AWS Fargate](https://img.shields.io/badge/Compute-ECS_Fargate-FF9900.svg?logo=amazon-aws&logoColor=white)
![RDS pgvector](https://img.shields.io/badge/Database-RDS_PostgreSQL_pgvector-4169E1.svg?logo=postgresql&logoColor=white)
![AWS Bedrock](https://img.shields.io/badge/AI-AWS_Bedrock-232F3E.svg?logo=amazon-aws&logoColor=white)

An enterprise-grade, cost-controlled generative AI platform provisioned entirely via **Infrastructure as Code (Terraform)** on AWS. 

Features **serverless event-driven document ingestion (S3 $\rightarrow$ Lambda $\rightarrow$ Bedrock Titan Embeddings)**, **private RDS PostgreSQL with pgvector**, **serverless ECS Fargate container execution**, **CloudWatch operational alarms**, and a **mandatory \$5.00 monthly cost control guardrail**.

---

## 🏛️ Cloud Architecture
[Document Upload] ──► S3 Bucket (AES256 Encrypted & 100% Private) │ [s3:ObjectCreated Notification] ▼ AWS Lambda (Serverless Ingestion Trigger) │ [bedrock:InvokeModel] (amazon.titan-embed-text-v2:0) │ [Generate 1024-dim Vector] ▼ RDS PostgreSQL (pgvector in Private Subnet) ▲ │ (Internal VPC Port 5432) Public Traffic ──► [ALB] ──► ECS Fargate API (0.25 vCPU, 0.5 GB RAM) │ [AWS Bedrock] (Claude 3.5 Sonnet Inference) │ CloudWatch (Operational Metrics, Dashboard & Alarms)

---

## 💰 Cost-Control & Safety Architecture
- **Mandatory AWS Budget Alert:** Configured in `budgets.tf` to trigger email alerts at 80% and 100% of the \$5.00 monthly spend threshold.
- **Serverless Compute:** ECS Fargate tasks and Lambda functions eliminate idle EC2 billing.
- **Automated Lifecycle Policy:** Inactive S3 documents transition to `STANDARD_IA` after 30 days.
- **Zero Public DB Exposure:** RDS PostgreSQL is deployed in private subnets with credentials dynamically provisioned through **AWS Secrets Manager**.

---

## ⚖️ Architectural Comparison: AWS Bedrock vs. Self-Hosted Custom Stack

| Capability | AWS Bedrock Managed Platform | Self-Hosted Custom Stack (P1/P2/P3) | Production Recommendation |
|---|---|---|---|
| **Retrieval & RAG** | Bedrock Knowledge Bases (OpenSearch Serverless) | Custom pgvector (HNSW) + BM25 RRF | **Custom Stack**: Avoids ~$350/mo OpenSearch baseline charges. |
| **Agent State** | Bedrock Agents (Managed ReAct loop) | LangGraph StateGraph (Native Checkpointers) | **LangGraph**: Mandatory for deterministic enterprise compliance & HITL. |
| **Model Serving** | Bedrock On-Demand (Pay per token) | vLLM (PagedAttention, AWQ 4-bit) | **Hybrid**: Bedrock for frontier reasoning; vLLM for high-volume extraction. |

*(Read the full architectural report in [results/bedrock_vs_custom_spike.md](results/bedrock_vs_custom_spike.md)).*

---

## 🚀 Deployment Instructions

### Prerequisites
- AWS CLI configured with credentials (`aws configure`)
- Terraform >= 1.5.0

### Initialize & Plan Infrastructure
```bash
cd terraform
terraform init
terraform plan
```

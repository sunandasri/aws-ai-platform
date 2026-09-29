# Architectural Comparison Spike: AWS Bedrock Managed Platform vs. Self-Hosted Custom Stack

A detailed engineering trade-off comparison between fully managed AWS Bedrock native services and custom open-source implementations (P1 RAG, P2 LangGraph, P3 vLLM).

---

## 1. Retrieval & Vector Search: Bedrock Knowledge Bases vs. Custom pgvector (HNSW + BM25)

| Dimension | AWS Bedrock Knowledge Bases | Custom Stack (P1 pgvector + BM25 + RRF) |
|---|---|---|
| **Underlying Tech** | Managed OpenSearch Serverless / Pinecone / Aurora | PostgreSQL 16 with `pgvector` HNSW index |
| **Search Paradigm** | Standard semantic vector search (+ optional hybrid) | Hybrid Search: Dense + BM25 with Reciprocal Rank Fusion (RRF) |
| **Reranking** | Coherent rerankers available via Bedrock API | Local Cross-Encoder (`ms-marco-MiniLM-L-6-v2`) |
| **Minimum Cost** | **High** (~$350+/month minimum for OpenSearch Serverless OCUs) | **Near-Zero** ($15/month for RDS `db.t4g.micro` or free-tier) |
| **Customizability** | Fixed chunking and retrieval parameters | Complete control over chunk token boundaries and rank formulas |
| **Verdict** | Best for rapid enterprise MVPs where cloud budget is not constrained. | **Superior for production cost control, custom RRF tuning, and multi-tenant DB queries.** |

---

## 2. Multi-Agent Systems: AWS Bedrock Agents vs. LangGraph StateGraph

| Dimension | AWS Bedrock Agents | LangGraph StateGraph (P2) |
|---|---|---|
| **Orchestration** | Managed ReAct prompt loop executed on AWS servers | Deterministic state machine with cyclic graphs and typed schemas |
| **State Persistence** | Managed session state across Lambda invocations | Transactional checkpointers (Postgres, Redis, Memory) with thread IDs |
| **Human-in-the-Loop** | ReturnControl API (complex polling architecture) | **Native `interrupt()` and `resume` commands** |
| **Tool Protocol** | OpenAPI schemas via Lambda functions | **Model Context Protocol (MCP)** + local Python tools |
| **Vendor Lock-In** | 100% AWS proprietary | **Zero lock-in** (runs on AWS, GCP, Azure, or on-prem) |
| **Verdict** | Good for simple task execution with AWS services. | **Mandatory for complex enterprise compliance, fine-grained control, and auditability.** |

---

## 3. Model Serving: Bedrock On-Demand (Claude 3.5 / Titan) vs. Self-Hosted vLLM

| Dimension | AWS Bedrock On-Demand APIs | Self-Hosted vLLM (P3 AWQ 4-bit) |
|---|---|---|
| **Cold Start** | Instant (Zero cold start) | 30–60 seconds initial container load time |
| **Cost at Low Volume** | **Lowest** (pay only for tokens consumed) | Fixed cost for running GPU instance (e.g. g5.xlarge ~$730/mo) |
| **Cost at High Volume (>50M tokens/day)** | High token billing ($3–$15 per million tokens) | **Lowest** ($0.20–$0.50 per million tokens amortized) |
| **Data Privacy** | Shared multi-tenant model endpoints (guaranteed zero training) | 100% isolated inside private VPC with zero outbound internet |
| **Throughput & Batching** | Throttled by AWS account quotas | **Maximum** (Continuous batching + PagedAttention) |
| **Verdict** | Ideal for frontier reasoning (Claude 3.5 Sonnet) and variable workloads. | **Ideal for high-volume, specialized domain models (Qwen 1.5B) with strict data isolation.** |

---

## Summary Engineering Recommendation
A modern production architecture adopts a **Hybrid Enterprise Pattern**:
- Use **AWS Bedrock (Claude 3.5 Sonnet)** as the frontier reasoning engine for complex synthesis and guardrails.
- Use **Custom pgvector (HNSW) + BM25 RRF** for retrieval to avoid massive OpenSearch Serverless baseline costs.
- Use **LangGraph** for multi-agent workflows to guarantee deterministic state transitions and native human-in-the-loop approvals.
- Use **vLLM on ECS/EC2** for high-volume, low-latency extraction steps where per-token API costs would otherwise be prohibitive.

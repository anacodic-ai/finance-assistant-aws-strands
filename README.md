# Multi-Agent Financial Advisory System
### Built with AWS Strands Agents + Amazon Bedrock

A hands-on example of how to build multi-agent AI systems using the [Strands Agents SDK](https://strandsagents.com/latest/) and [Amazon Bedrock](https://aws.amazon.com/bedrock). The system mimics how a real financial advisory firm works — specialized agents collaborating under an orchestrator.

---

## How It Works (End-to-End Flow)

```
USER
 │
 │  "I make $6000/month and want to invest $500. Help me budget and pick stocks."
 │
 ▼
┌─────────────────────────────────────────────────────┐
│              ORCHESTRATOR AGENT                     │
│                  (main.py)                          │
│                                                     │
│  1. Reads user query                                │
│  2. Decides which agent(s) to call                  │
│  3. Calls agents as tools                           │
│  4. Synthesizes a combined response                 │
└──────────────┬──────────────────┬───────────────────┘
               │                  │
     budget    │                  │  investment
     question  │                  │  question
               ▼                  ▼
┌──────────────────────┐  ┌──────────────────────────┐
│    BUDGET AGENT      │  │  FINANCIAL ANALYSIS AGENT │
│   (budget_agent.py)  │  │ (financial_analysis_      │
│                      │  │         agent.py)         │
│  Tools:              │  │                           │
│  • calculate_budget  │  │  Tools:                   │
│  • create_chart      │  │  • get_stock_analysis     │
│  • calculator        │  │  • create_portfolio       │
│                      │  │  • compare_stocks         │
└──────────┬───────────┘  └────────────┬──────────────┘
           │                           │
           ▼                           ▼
┌─────────────────────────────────────────────────────┐
│                AMAZON BEDROCK                       │
│                                                     │
│          Model: Amazon Nova Lite                    │
│          (us.amazon.nova-lite-v1:0)                 │
│                                                     │
│   • Runs inference for all agents                   │
│   • Decides when/which tools to call               │
│   • Generates final natural language responses      │
└─────────────────────────────────────────────────────┘
```

---

## Strands Framework — Core Concepts

```
┌─────────────────────────────────────────────────────────────────┐
│                    STRANDS AGENT ANATOMY                        │
│                                                                 │
│   Agent(                                                        │
│     model      ──► BedrockModel  ──► Amazon Bedrock API        │
│     system_prompt ──► Defines agent personality & rules        │
│     tools      ──► Python functions the LLM can call           │
│     conversation_manager ──► Manages context window            │
│   )                                                             │
│                                                                 │
│   @tool                                                         │
│   def my_tool(param: str) -> str:     ◄── Decorated functions  │
│       """Docstring = tool description for the LLM"""           │
│       return result                                             │
└─────────────────────────────────────────────────────────────────┘
```

---

## Multi-Agent Pattern (Agent-as-Tool)

This project uses the **Agent-as-Tool** pattern — each specialist agent is wrapped as a `@tool` so the orchestrator can call it like any other function:

```
                    ┌─────────────────┐
                    │   @tool          │
                    │ budget_agent_    │
                    │    tool()        │   ◄── Budget Agent
                    │                 │       wrapped as a tool
                    └────────┬────────┘
                             │
┌────────────────────────────▼────────────────────────────────┐
│                    ORCHESTRATOR AGENT                        │
│                                                              │
│   tools = [budget_agent_tool, financial_analysis_agent_tool] │
│                                                              │
│   LLM decides:                                               │
│   • Which tool to call                                       │
│   • What query to pass                                       │
│   • How to combine the results                               │
└────────────────────────────┬────────────────────────────────┘
                             │
                    ┌────────▼────────┐
                    │   @tool          │
                    │ financial_       │
                    │ analysis_agent_  │   ◄── Financial Agent
                    │    tool()        │       wrapped as a tool
                    └─────────────────┘
```

---

## Conversation Memory Flow

```
Turn 1: "I make $5000/month"
  └──► Stored in agent.messages

Turn 2: "How much should I save?"
  └──► Agent has context from Turn 1
       └──► Answers: "Based on your $5000 income, save $1000 (20%)"

                ┌────────────────────────────────┐
                │  SummarizingConversationManager │
                │                                │
                │  • Keeps last N messages        │
                │  • Summarizes older messages    │
                │  • Stays within token limits    │
                └────────────────────────────────┘
```

---

## Project Structure

```
finance-assistant-aws-strands/
│
├── main.py                    # Orchestrator agent — entry point
├── budget_agent.py            # Budget specialist agent + tools
├── financial_analysis_agent.py # Investment specialist agent + tools
│
├── utils/
│   ├── guardrail.py           # Bedrock guardrail setup
│   ├── message_formatter.py   # Pretty-print conversation history
│   └── agentcore_utils.py     # AgentCore deployment helpers
│
├── lab1-...ipynb              # Step-by-step: build Budget Agent
├── lab2-...ipynb              # Step-by-step: build multi-agent system
├── lab3-...ipynb              # Step-by-step: deploy to AgentCore
│
├── .env.example               # Copy to .env and fill in credentials
├── requirements.txt           # Python dependencies
└── images/                    # Architecture diagrams
```

---

## Setup

```bash
# 1. Clone and enter the project
git clone https://github.com/anacodic-ai/learn.git
cd learn

# 2. Create virtual environment
python3 -m venv .venv
source .venv/bin/activate       # Mac/Linux
# .venv\Scripts\activate        # Windows

# 3. Install dependencies
pip install -r requirements.txt

# 4. Configure credentials
cp .env.example .env
# Edit .env and add your AWS keys

# 5. Run
python main.py
```

---

## Prerequisites

- Python 3.9+
- AWS account with Amazon Bedrock access
- IAM user with `AmazonBedrockFullAccess` (or `AmazonBedrockLimitedAccess` minimum)
- AWS region: `us-east-1` (Nova Lite is available here)

---

## Running the App

```bash
python main.py
```

You'll see an interactive prompt:

```
=======================================================
💰  Multi-Agent Financial Advisor
=======================================================
Example questions you can ask:
  • I make $6000/month, help me budget
  • I spend $800/month on dining out, is that too much?
  • Analyze Apple stock
  • Create a moderate risk portfolio for $10,000
  • Compare Tesla and Apple stocks over the last year

Type 'exit' or 'quit' to quit.
=======================================================

You: I make $6000/month, help me budget
...
You: exit
Goodbye!
```

The agent remembers context across turns — you can follow up without repeating yourself.

---

## Labs Overview

| Lab | File | What You Build |
|-----|------|----------------|
| Lab 1 | `lab1-...ipynb` | Single Budget Agent — tools, guardrails, structured output |
| Lab 2 | `lab2-...ipynb` | Multi-agent orchestration — agent-as-tool pattern |
| Lab 3 | `lab3-...ipynb` | Deploy to Amazon Bedrock AgentCore (production) |

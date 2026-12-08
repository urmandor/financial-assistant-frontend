# Decisions

## Keep the chat contract stable during the LangGraph migration

The frontend sends `POST /api/chat` with JSON `{message, history}`. Each
history entry has `role` and `content`. The backend returns a JSON object
with a string `reply`. New fields are additive and optional for clients
using the existing contract.

The backend owns LangGraph execution, state, and checkpointing. Existing
clients can continue sending chat requests without supplying a graph thread
ID, checkpoint ID, or graph state.

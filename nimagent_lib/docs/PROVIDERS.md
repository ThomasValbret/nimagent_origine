# Providers

`nimagent_lib` supports multiple LLM providers through a unified `Provider` abstraction. 

## Local Providers
We heavily emphasize local inference to ensure data privacy and full control over the `MissionLoop`.
- **LMStudio**: Seamless HTTP integration for local models.
- **Ollama**: Supported out of the box for fast prototyping.
- **Llama.cpp**: Direct API connectivity.

## Cloud Providers
- **OpenAI Compatible**: Connect to any OpenAI-compatible API.
- **Anthropic**: Support for Claude models and their specific tool-use dialects.
- **Gemini**: Support for Google's models.

## Model Suitability Gate
Before launching a mission, the SDK employs the `ModelSuitabilityGate`. This ensures that the selected provider has the appropriate context window size and tool-calling capabilities to succeed in the requested task.

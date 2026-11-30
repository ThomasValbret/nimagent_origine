# Public Installation Acceptance

This document describes how to perform the final verification of the `nimagent_lib` package after it has been published to GitHub. This validates that external users can install and use the package seamlessly.

## Step 1: Sandbox Setup
To ensure we do not run tests using files from our local development workspace, perform the test in an empty temporary directory:

```bash
mkdir -p /tmp/nimagent_acceptance_test
cd /tmp/nimagent_acceptance_test
```

## Step 2: Install from Public URL & Tag
Run Nimble to download and install the SDK from the public GitHub repository at the exact pre-release tag:

```bash
nimble install -y "https://github.com/Tr1umV1RAT/nimagent_lib@#v0.1.0-beta.1"
```

## Step 3: Create External Consumer
Create a test file named `consumer_smoke.nim` in the temporary folder:

```nim
# consumer_smoke.nim
import nimagent

# 1. Create a basic assistant instance using the public API facade
let client = newNimAgentClient(
  provider = "mock",
  apiKey = "mock-key",
  model = "mock-model"
)

# 2. Check public type properties
echo "Assistant Client type: ", client.provider

# 3. Compile check passes
echo "Successfully loaded nimagent library!"
```

## Step 4: Compile the Consumer
Compile the consumer program. It should fetch `nimagent` directly from the globally installed location:

```bash
nim c -r consumer_smoke.nim
```

Ensure that:
- It compiles without path warnings.
- It doesn't rely on local paths (e.g. no references to `../src`).
- It outputs:
  ```
  Assistant Client type: mock
  Successfully loaded nimagent library!
  ```

## Step 5: Clean Up
Uninstall the pre-release package from the local nimble environment:

```bash
nimble uninstall -y nimagent
```

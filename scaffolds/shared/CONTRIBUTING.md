# Contributing

This project welcomes contributions and suggestions. Most contributions require
you to agree to a Contributor License Agreement (CLA) declaring that you have the
right to, and actually do, grant us the rights to use your contribution. For
details, visit [https://cla.opensource.microsoft.com](https://cla.opensource.microsoft.com).

When you submit a pull request, a CLA bot will automatically determine whether
you need to provide a CLA and decorate the PR appropriately (e.g., status check,
comment). Simply follow the instructions provided by the bot. You will only need
to do this once across all repos using our CLA.

## Prerequisites

- [Azure Developer CLI (azd)](https://learn.microsoft.com/azure/developer/azure-developer-cli/install-azd)
- [Azure CLI](https://learn.microsoft.com/cli/azure/install-azure-cli)
- [Node.js 22+](https://nodejs.org/)
- [Python 3.12+](https://www.python.org/)
- [Docker](https://www.docker.com/)

## Development Setup

1. Fork and clone the repository.
2. Copy `.env.example` to `.env` and fill in your values.
3. Install dependencies:

   ```bash
   npm install
   pip install -r requirements.txt
   ```

4. Log in to Azure:

   ```bash
   azd auth login
   az login
   ```

5. Provision the development environment:

   ```bash
   azd up
   ```

## Running Tests

Run the full test suite before submitting changes:

```bash
npm test
```

For linting:

```bash
npm run lint
```

## Submitting Changes

1. Create a feature branch from `main`.
2. Make your changes with clear, descriptive commit messages.
3. Ensure all tests pass and linting is clean.
4. Push your branch and open a pull request against `main`.
5. Fill in the pull request template with a description of your changes.
6. Wait for CI checks to pass and address any review feedback.

## Code of Conduct

This project has adopted the
[Microsoft Open Source Code of Conduct](https://opensource.microsoft.com/codeofconduct/).
For more information see the
[Code of Conduct FAQ](https://opensource.microsoft.com/codeofconduct/faq/) or
contact [opencode@microsoft.com](mailto:opencode@microsoft.com) with any
additional questions or comments.

# Azure Cloud Resume Challenge

A static resume site on Azure with a live visitor counter. The infrastructure is defined in Terraform, and GitHub Actions runs the tests and deploys the website on every push to `main`.

Live site: https://jessecloudresume.z33.web.core.windows.net/

## Architecture

- **Frontend:** a static HTML page hosted on Azure Storage static website hosting.
- **Visitor counter API:** a Python Azure Function (HTTP trigger) that increments a counter stored in Azure Cosmos DB and returns the count to the page.
- **Infrastructure as Code:** Terraform in `infra/` manages the resource group, storage account, Cosmos DB account, database and container, and the Function App with its service plan.
- **CI/CD:** GitHub Actions in `.github/workflows/deploy.yml`. The `test` job runs the unit tests. The `deploy` job logs in to Azure with OIDC (no stored passwords) and uploads `index.html` to the website.

## Repository layout

```
index.html              Resume page (deployed to Azure Storage)
api/                    Azure Function (Python) and unit tests
infra/                  Terraform configuration
.github/workflows/      CI/CD pipeline
```

## Running the tests

```bash
cd api
pip install -r requirements.txt -r requirements-dev.txt
python -m pytest
```

The tests mock Cosmos DB, so they run without any Azure resources.

## Deployment

- **Website:** deployed automatically by the pipeline on every push to `main`.
- **Function App:** currently deployed manually from VS Code (Azure Functions extension). Automating this step is a known gap.
- **Infrastructure:** `terraform plan` in `infra/` shows no changes against the live resources.

## Known gaps

- The Function App code deploy is not yet automated in the pipeline.
- The integration test against the deployed API has not been written yet.
- The pipeline's Azure service principal has Contributor on the resource group. This should be narrowed to least privilege.# azure-cloud-resume
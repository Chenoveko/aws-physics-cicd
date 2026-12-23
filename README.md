# AWS Physics CI/CD

Automated CI/CD infrastructure for scientific computing
applications developed in Rust, with formal verification
using Lean and deployment on AWS.


## Architecture 

```mermaid
flowchart TD
    A["GitHub Repository"]

    subgraph CI["Continuous Integration - GitHub Actions"]
        B["Rust Build"]
        C["Rust Unit & Integration Tests"]
        D["Lean Formal Verification"]
        E["Terraform Validation"]
        F{"All Checks Passed?"}

        B --> F
        C --> F
        D --> F
        E --> F
    end

    A --> B
    A --> C
    A --> D
    A --> E

    F -->|No| G["Pipeline Failed"]
    F -->|Yes| H["Trigger Jenkins"]

    subgraph CD["Continuous Delivery - Jenkins"]
        H --> I["Checkout & Artifact Retrieval"]
        I --> J["Terraform Plan & Apply"]
        J --> K["Deploy Rust Application"]
        K --> L["Execute Scientific Computations"]
        L --> M["Collect Results"]
    end

    subgraph AWS["Amazon Web Services"]
        J -.-> N["AWS Infrastructure"]
        N --> O["Amazon EC2"]
        O --> P["Rust Scientific Application"]
        M --> Q["Amazon S3"]
    end
```






## Technologies

- GitHub Actions
- Jenkins
- Rust
- Lean 4
- Terraform
- Amazon Web Services (AWS)
- Docker (if required)

## Project Structure

[Repository structure]

## CI/CD Pipeline

[Pipeline description]

## Scientific Applications

[Physics problems and numerical methods]

## Formal Verification

[Lean mathematical properties and proofs]

## Infrastructure Deployment

[Terraform and AWS deployment instructions]

## Getting Started

[Installation and execution instructions]

## License

[Apache-2.0](LICENSE.txt)
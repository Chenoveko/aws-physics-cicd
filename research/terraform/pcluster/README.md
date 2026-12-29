```mermaid
flowchart TD
    T["Terraform: módulo ParallelCluster"] --> API["API de ParallelCluster"]
    API --> APIG["API Gateway"]
    API --> L["Lambda"]
    API --> IAM["Roles IAM"]

    T --> NET["Red AWS"]
    NET --> VPC["VPC"]
    VPC --> SUB["Subredes y rutas"]

    API --> C["Clúster ParallelCluster"]
    SUB --> C
    C --> H["Head node"]
    C --> F["Nodos de cómputo Slurm"]
```
# Single EC2 Computation on AWS

This project uses **terraform** to provision a single EC2 instance for running computations, with internet access from a public subnet and an S3 bucket for source code and computation results. 

## Architecture

<p align="center">
  <img src="assets/single_ec2_computation.svg" alt="single-ec2-computation" width="800"/>
</p>

### SSH access to EC2 
To connect to the ec2

```bash
ssh -i .\key_pair\physics-dev-ec2.pem ec2-user@<public_ec2_ip>
```

## [Diagram as code](https://diagrams.mingrammer.com/)

```python
from diagrams import Cluster, Diagram, Edge
from diagrams.aws.compute import EC2
from diagrams.aws.general import Users
from diagrams.aws.network import InternetGateway, RouteTable
from diagrams.aws.storage import S3
from diagrams.onprem.network import Internet

graph_attr = {
    "splines": "ortho",
    "pad": "0.8",
    "nodesep": "0.9",
    "ranksep": "1.2",
    "fontname": "DejaVu Sans",
    "fontsize": "16",
    "fontcolor": "#0F172A",
    "bgcolor": "#FFFFFF",
    "labelloc": "t",
}

aws_attr = {
    "bgcolor": "#F8FAFC",
    "pencolor": "#CBD5E1",
    "penwidth": "1.8",
    "style": "rounded",
    "fontname": "DejaVu Sans",
    "fontsize": "12",
    "fontcolor": "#0F172A",
}

vpc_attr = {
    "bgcolor": "#FAF8FF",
    "pencolor": "#7C3AED",
    "penwidth": "2.0",
    "style": "rounded",
    "fontname": "DejaVu Sans",
    "fontsize": "12",
    "fontcolor": "#5B21B6",
}

subnet_attr = {
    "bgcolor": "#EEF4E6",
    "pencolor": "#5B8C2A",
    "penwidth": "1.8",
    "style": "rounded",
    "fontname": "DejaVu Sans",
    "fontsize": "11",
    "fontcolor": "#3F6212",
}

sg_attr = {
    "bgcolor": "#FFFFFF",
    "pencolor": "#DC2626",
    "penwidth": "1.5",
    "style": "dashed,rounded",
    "fontname": "DejaVu Sans",
    "fontsize": "10",
    "fontcolor": "#1E293B",
}

s3_cluster_attr = {
    "bgcolor": "#F0FDF4",
    "pencolor": "#16A34A",
    "penwidth": "1.6",
    "style": "rounded",
    "fontname": "DejaVu Sans",
    "fontsize": "11",
    "fontcolor": "#166534",
}

edge_base = {
    "fontname": "DejaVu Sans",
    "fontsize": "10",
    "fontcolor": "#334155",
    "penwidth": "1.8",
}

with Diagram(
    "Single EC2 computation\nArchitecture for single-instance computational workloads with S3 storage",
    filename="single_ec2_architecture_clean",
    show=False,
    direction="LR",
    graph_attr=graph_attr,
    edge_attr=edge_base,
    outformat="png",
):
    user = Users("User & Client\nYour public IPv4 /32")
    internet = Internet("Internet")

    with Cluster("AWS Cloud", graph_attr=aws_attr):
        with Cluster("VPC", graph_attr=vpc_attr):
            igw = InternetGateway("Internet\nGateway")
            rtb = RouteTable("Public Route Table\n0.0.0.0/0 -> IGW")

            with Cluster("Public Subnet", graph_attr=subnet_attr):
                with Cluster(
                    "Security Group\nIN: SSH from your IPv4 /32\nOUT: all IPv4",
                    graph_attr=sg_attr,
                ):
                    instance = EC2("Computation instance\nPublic IPv4 + IAM role")

        with Cluster("S3 Private Storage", graph_attr=s3_cluster_attr):
            storage = S3(
                "Private bucket\nsource/rust-source.zip\nresults/*\nSSE-S3 encryption"
            )

    # Flujo principal de entrada/salida
    user >> Edge(label="SSH TCP/22", color="#15803D", fontcolor="#15803D") >> internet
    internet >> Edge(color="#475569") >> igw
    igw >> Edge(color="#475569") >> rtb
    rtb >> Edge(label="SSH in / internet out", color="#475569") >> instance

    # Conexión lógica a S3 (vía IGW en la ruta pública)
    instance >> Edge(
        label="HTTPS via IGW:\nUpload results/*",
        color="#7C3AED",
        fontcolor="#5B21B6",
    ) >> storage

    storage >> Edge(
        label="HTTPS via IGW:\nDownload source archive",
        color="#7C3AED",
        fontcolor="#5B21B6",
        style="dashed",
    ) >> instance
```
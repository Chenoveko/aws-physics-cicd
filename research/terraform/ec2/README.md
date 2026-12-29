# Deploying an NGINX Server in AWS

In this project, we will be deploying an NGINX server in AWS. We will create a new VPC, set up public and private subnets, and deploy an EC2 instance using the Ubuntu AMI. Later, we will replace the instance with an NGINX Bitnami AMI and associate it with a security group. Finally, we will test the website accessibility and tag the resources with project information. Make sure to use Terraform for as many resources as possible, and remember to delete all the resources at the end of the project to avoid unnecessary costs.

# Arquitecture

<img src="nginx_arch.svg" alt="deploy-vpc-ec2-instance" width="400"/>

# [Diagram as code](https://diagrams.mingrammer.com/) 

```python
from diagrams import Cluster, Diagram, Edge
from diagrams.aws.compute import EC2
from diagrams.aws.general import Users
from diagrams.aws.network import InternetGateway, RouteTable, VPC

graph_attr = {
    "splines": "ortho",
    "pad": "0.6",
    "nodesep": "0.8",
    "ranksep": "1.1",
    "fontname": "Helvetica",
    "fontsize": "12",
}

vpc_attr = {
    "bgcolor": "#FAF8FF",
    "pencolor": "#7C3AED",
    "penwidth": "2",
    "style": "rounded",
}

subnet_attr = {
    "bgcolor": "#EEF4E6",
    "pencolor": "#5B8C2A",
    "penwidth": "1.8",
    "style": "rounded",
}

sg_attr = {
    "bgcolor": "#FFFFFF",
    "pencolor": "#DC2626",
    "penwidth": "1.5",
    "style": "dashed",
}

edge_flow = Edge(color="#475569", penwidth="1.6")

with Diagram(
    "",
    filename="vpc_nginx_ultra_clean",
    show=False,
    direction="LR",
    graph_attr=graph_attr,
    outformat="png",
):
    internet = Users("Internet")

    with Cluster("VPC", graph_attr=vpc_attr):
        # Referencia visual aislada arriba a la izquierda sin alterar el flujo
        with Cluster("", graph_attr={"style": "invis"}):
            vpc_ref = VPC("VPC")

        igw = InternetGateway("Internet Gateway")
        rtb = RouteTable("Public RTB")

        with Cluster("Public subnet", graph_attr=subnet_attr):
            with Cluster("Security group · 80 / 443", graph_attr=sg_attr):
                nginx = EC2("NGINX")

        vpc_ref - Edge(style="invis") - igw
        igw >> edge_flow >> rtb >> edge_flow >> nginx

    internet << Edge(color="#0F172A", penwidth="1.8", dir="both") >> igw
```
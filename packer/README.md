# Packer: creacion de AMI Amazon Linux 2023

Este directorio contiene la configuracion de Packer para crear una AMI personalizada de Amazon Linux 2023 en la region `eu-south-2`. Durante el proceso, Packer inicia una instancia EC2 temporal, actualiza todos los paquetes disponibles y crea una AMI a partir de esa instancia.

## Archivos

- `aws-amazon-linux-2023.pkr.hcl`: plantilla de Packer y provisionamiento.
- `packer_build.sh`: script para dar formato, validar, inicializar y ejecutar Packer.

## Como funciona

```mermaid
flowchart LR
    Packer[Maquina con Packer]
    AMIBase[AMI base Amazon Linux 2023]
    Subnet[Subnet publica en eu-south-2]
    IGW[Internet Gateway]
    EC2[Instancia EC2 temporal]
    Actualizacion[DNF actualiza todos los paquetes]
    Limpieza[Eliminar caches DNF]
    AMI[AMI personalizada]

    Packer -->|Consulta la AMI base| AMIBase
    Packer -->|Crea la instancia temporal| Subnet
    Subnet --> EC2
    Subnet --> IGW
    EC2 -->|Conexion SSH y provisionamiento| Actualizacion
    Actualizacion --> Limpieza
    Limpieza -->|Crea snapshot e imagen| AMI
```

Packer crea recursos temporales como instancia EC2, key pair y security group. Estos recursos se eliminan al finalizar el build. La AMI resultante se conserva en la cuenta AWS hasta que se registre manualmente.

## Configuracion actual

| Elemento | Valor |
|---|---|
| Region | `eu-south-2` |
| Tipo de instancia | `t3.micro` |
| Usuario SSH | `ec2-user` |
| Arquitectura | `x86_64` |
| Prefijo de AMI | `amazon-linux-2023` |
| Subnet | `subnet-0852c74a8cae8e1d8` |
| AMI base | Amazon Linux 2023, ultima version con kernel 6.18 |

La AMI base se selecciona con este filtro:

```hcl
name                = "al2023-ami-2023.*-kernel-6.18-x86_64"
root-device-type    = "ebs"
virtualization-type = "hvm"
architecture        = "x86_64"
most_recent         = true
owners              = ["amazon"]
```

Al finalizar, Packer usa una variable de tiempo para crear un nombre unico:

```text
amazon-linux-2023-YYYYMMDDhhmmss
```

## Requisitos

Instala:

- Packer 1.8.4 o posterior.
- AWS CLI.
- Acceso a una cuenta AWS.
- Una VPC y una subnet publica en `eu-south-2`.
- Conectividad entre Packer y el puerto 22 de la instancia temporal.
- Permisos IAM para crear y eliminar recursos EC2 temporales y AMIs.

Comprueba las herramientas y las credenciales:

```bash
packer version
aws --version
aws sts get-caller-identity
```

Configura la region si no esta definida por el perfil AWS:

```bash
export AWS_REGION=eu-south-2
export AWS_DEFAULT_REGION=eu-south-2
```

No guardes claves AWS en el repositorio ni en archivos Packer.

## Permisos IAM

La identidad AWS usada por Packer necesita como minimo:

- `ec2:DescribeImages`, `ec2:DescribeInstances` y `ec2:DescribeInstanceStatus`.
- `ec2:DescribeVpcs`, `ec2:DescribeSubnets` y `ec2:DescribeSecurityGroups`.
- `ec2:CreateSecurityGroup`, `ec2:DeleteSecurityGroup` y `ec2:AuthorizeSecurityGroupIngress`.
- `ec2:CreateKeyPair` y `ec2:DeleteKeyPair`.
- `ec2:RunInstances`, `ec2:StopInstances` y `ec2:TerminateInstances`.
- `ec2:CreateImage` y `ec2:DeregisterImage`.
- `ec2:CreateTags` y `ec2:DeleteTags`.
- `ec2:DescribeVolumes`, `ec2:CreateVolume` y `ec2:DeleteVolume`.

Los permisos de snapshots dependen de las operaciones que Packer realice con el builder `amazon-ebs`.

## Usar otra subnet

Comprueba las subnets disponibles:

```bash
aws ec2 describe-subnets \
  --region eu-south-2 \
  --query 'Subnets[*].[SubnetId,VpcId,AvailabilityZone,MapPublicIpOnLaunch]' \
  --output table
```

La subnet puede cambiarse desde la linea de comandos:

```bash
packer build \
  -var="subnet_id=subnet-NUEVA" \
  aws-amazon-linux-2023.pkr.hcl
```

Tambien puede modificarse el valor por defecto de `subnet_id` en el archivo HCL.

## Crear la AMI

Desde este directorio, ejecuta:

```bash
./packer_build.sh -f aws-amazon-linux-2023.pkr.hcl
```

La opcion `-f` es obligatoria. Sin ella, el script muestra:

```text
Error: missing required option -f <packer-file>
Usage: packer_build.sh -f <packer-file>
```

El script ejecuta este flujo:

1. Comprueba que `-f` tenga un valor.
2. Comprueba que el archivo HCL exista.
3. Muestra la version de Packer.
4. Ejecuta `packer fmt` sobre los archivos HCL.
5. Ejecuta `packer validate` sobre el archivo seleccionado.
6. Ejecuta `packer init` para descargar o actualizar el plugin Amazon.
7. Ejecuta el build con limpieza, una sola ejecucion paralela y reemplazo forzado si el nombre coincide.

Comandos equivalentes ejecutados manualmente:

```bash
packer fmt aws-amazon-linux-2023.pkr.hcl
packer validate aws-amazon-linux-2023.pkr.hcl
packer init aws-amazon-linux-2023.pkr.hcl
packer build --force -on-error=cleanup -parallel-builds=1 aws-amazon-linux-2023.pkr.hcl
```

## Actualizacion de paquetes

El provisioner ejecuta:

```bash
sudo dnf upgrade --refresh -y
sudo dnf clean all
sudo rm -rf /var/cache/dnf
```

El archivo HCL actual usa esta limpieza:

```hcl
sudo dnf upgrade --refresh -y
sudo dnf clean all
sudo rm -rf /var/cache/dnf
```

La actualizacion descarga los metadatos recientes y actualiza todos los paquetes disponibles. Los comandos finales eliminan metadatos y caches DNF antes de crear la AMI.

Para comprobar las actualizaciones dentro de una instancia creada desde la AMI:

```bash
sudo dnf check-update
sudo dnf upgrade --refresh -y
```

## Validar sin construir

Para comprobar formato y sintaxis:

```bash
packer fmt -check aws-amazon-linux-2023.pkr.hcl
packer validate aws-amazon-linux-2023.pkr.hcl
```

`packer fmt -check` devuelve un error si el archivo no sigue el formato de Packer. `packer validate` comprueba variables, bloques y configuracion local, pero necesita que las credenciales y el entorno AWS sean validos.

## Consultar la AMI creada

Localiza las AMIs creadas por este proceso:

```bash
aws ec2 describe-images \
  --region eu-south-2 \
  --owners self \
  --filters "Name=name,Values=amazon-linux-2023-*" \
  --query 'Images[*].[ImageId,Name,CreationDate,State]' \
  --output table
```

La AMI puede utilizarse en instancias EC2, Launch Templates, Auto Scaling Groups o templates Terraform mediante su `ImageId`.

## Solucion de problemas

### VPCIdNotSpecified: No default VPC

Packer no necesita una VPC por defecto si recibe una subnet valida mediante `subnet_id`.

```bash
packer build \
  -var="subnet_id=subnet-0852c74a8cae8e1d8" \
  aws-amazon-linux-2023.pkr.hcl
```

Comprueba que la subnet existe y pertenece a una VPC activa:

```bash
aws ec2 describe-subnets \
  --region eu-south-2 \
  --subnet-ids subnet-0852c74a8cae8e1d8
```

### Fallo de conexion SSH

Revisa:

- La subnet tiene asignacion de IP publica o un mecanismo de acceso compatible.
- La route table tiene salida a Internet cuando Packer se ejecuta fuera de AWS.
- El security group permite el puerto 22 desde Packer.
- El usuario configurado es `ec2-user`.
- El key pair temporal puede ser creado por Packer.

### AMI base no encontrada

Comprueba las AMIs disponibles:

```bash
aws ec2 describe-images \
  --region eu-south-2 \
  --owners amazon \
  --filters "Name=name,Values=al2023-ami-2023*-kernel-6.18-x86_64" \
  --query 'Images[*].[ImageId,Name,CreationDate]' \
  --output table
```

Si Amazon publica una nomenclatura o kernel nuevo, adapta el filtro en `source_ami_filter`.

### El plugin Amazon no se instala

Inicializa explicitamente el plugin:

```bash
packer init aws-amazon-linux-2023.pkr.hcl
```

Comprueba tambien el acceso a internet y a GitHub, ya que Packer descarga el plugin desde `github.com/hashicorp/amazon`.

## Eliminar una AMI antigua

Antes de eliminarla, sustituye todas las referencias en instancias, Launch Templates y Auto Scaling Groups:

```bash
aws ec2 deregister-image \
  --region eu-south-2 \
  --image-id ami-XXXXXXXX
```

Registrar una AMI no elimina sus snapshots EBS automaticamente. Revisa las snapshots asociadas y eliminarlas solo despues de confirmar que no se necesitan.
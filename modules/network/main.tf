# Network module: VPC, public / private-app / private-db subnets across several
# Availability Zones, Internet Gateway, optional NAT Gateway(s), route tables and
# an optional S3 gateway endpoint. The RDS subnet group belongs to the database module.

data "aws_availability_zones" "available" {
  state = "available"
}

locals {
  azs = slice(data.aws_availability_zones.available.names, 0, var.az_count)

  # One subnet per AZ and per tier. With a /16 VPC and 8 extra bits (/24),
  # this reproduces the layout requested by the project (10.20.0.0/16 example):
  #   public       -> 10.20.1.0/24,  10.20.2.0/24
  #   private app  -> 10.20.11.0/24, 10.20.12.0/24
  #   private db   -> 10.20.21.0/24, 10.20.22.0/24
  # Maps are keyed by AZ name, so adding/removing a zone never shifts the others.
  public_subnets      = { for i, az in local.azs : az => cidrsubnet(var.vpc_cidr, var.subnet_newbits, i + 1) }
  private_app_subnets = { for i, az in local.azs : az => cidrsubnet(var.vpc_cidr, var.subnet_newbits, i + 11) }
  private_db_subnets  = { for i, az in local.azs : az => cidrsubnet(var.vpc_cidr, var.subnet_newbits, i + 21) }

  # NAT Gateways: none, one shared, or one per AZ.
  nat_count = !var.enable_nat_gateway ? 0 : (var.single_nat_gateway ? 1 : length(local.azs))
  nat_azs   = slice(local.azs, 0, local.nat_count)

  # For each private AZ: the AZ whose NAT Gateway it uses (empty if NAT disabled).
  nat_route_targets = {
    for az in local.azs : az => (var.single_nat_gateway ? local.azs[0] : az)
    if var.enable_nat_gateway
  }
}

# ---------------------------------------------------------------- VPC + IGW

resource "aws_vpc" "this" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = merge(var.tags, { Name = "${var.name}-vpc" })
}

resource "aws_internet_gateway" "this" {
  vpc_id = aws_vpc.this.id

  tags = merge(var.tags, { Name = "${var.name}-igw" })
}

# ------------------------------------------------------------------ Subnets

resource "aws_subnet" "public" {
  for_each = local.public_subnets

  vpc_id                  = aws_vpc.this.id
  cidr_block              = each.value
  availability_zone       = each.key
  map_public_ip_on_launch = true

  tags = merge(var.tags, {
    Name = "${var.name}-public-${each.key}"
    Tier = "public"
  })
}

resource "aws_subnet" "private_app" {
  for_each = local.private_app_subnets

  vpc_id            = aws_vpc.this.id
  cidr_block        = each.value
  availability_zone = each.key

  tags = merge(var.tags, {
    Name = "${var.name}-private-app-${each.key}"
    Tier = "private-app"
  })
}

resource "aws_subnet" "private_db" {
  for_each = local.private_db_subnets

  vpc_id            = aws_vpc.this.id
  cidr_block        = each.value
  availability_zone = each.key

  tags = merge(var.tags, {
    Name = "${var.name}-private-db-${each.key}"
    Tier = "private-db"
  })
}

# --------------------------------------------------------- Public routing

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.this.id

  tags = merge(var.tags, { Name = "${var.name}-public-rt" })
}

resource "aws_route" "public_internet" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.this.id
}

resource "aws_route_table_association" "public" {
  for_each = aws_subnet.public

  subnet_id      = each.value.id
  route_table_id = aws_route_table.public.id
}

# ------------------------------------------------- NAT Gateway(s) (optional)

resource "aws_eip" "nat" {
  for_each = toset(local.nat_azs)

  domain = "vpc"

  tags = merge(var.tags, { Name = "${var.name}-nat-eip-${each.key}" })

  depends_on = [aws_internet_gateway.this]
}

resource "aws_nat_gateway" "this" {
  for_each = toset(local.nat_azs)

  allocation_id = aws_eip.nat[each.key].id
  subnet_id     = aws_subnet.public[each.key].id

  tags = merge(var.tags, { Name = "${var.name}-nat-${each.key}" })

  depends_on = [aws_internet_gateway.this]
}

# ------------------------------------------------ Private app routing (1 RT per AZ)

resource "aws_route_table" "private_app" {
  for_each = local.private_app_subnets

  vpc_id = aws_vpc.this.id

  tags = merge(var.tags, { Name = "${var.name}-private-app-rt-${each.key}" })
}

resource "aws_route" "private_app_nat" {
  for_each = local.nat_route_targets

  route_table_id         = aws_route_table.private_app[each.key].id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.this[each.value].id
}

resource "aws_route_table_association" "private_app" {
  for_each = aws_subnet.private_app

  subnet_id      = each.value.id
  route_table_id = aws_route_table.private_app[each.key].id
}

# ------------------------------------- Private DB routing (isolated: no Internet route)

resource "aws_route_table" "private_db" {
  vpc_id = aws_vpc.this.id

  tags = merge(var.tags, { Name = "${var.name}-private-db-rt" })
}

resource "aws_route_table_association" "private_db" {
  for_each = aws_subnet.private_db

  subnet_id      = each.value.id
  route_table_id = aws_route_table.private_db.id
}

# ------------------------------------------- S3 gateway endpoint (free, optional)

resource "aws_vpc_endpoint" "s3" {
  count = var.enable_s3_endpoint ? 1 : 0

  vpc_id            = aws_vpc.this.id
  service_name      = "com.amazonaws.${var.aws_region}.s3"
  vpc_endpoint_type = "Gateway"

  route_table_ids = concat(
    [for rt in aws_route_table.private_app : rt.id],
    [aws_route_table.private_db.id],
  )

  tags = merge(var.tags, { Name = "${var.name}-s3-endpoint" })
}

# Security groups for the three tiers, chained as the project requires:
#   Internet -> ALB (HTTP) -> application instances -> database
# Rules are separate resources (not inline) so the groups can reference each other
# without creating a dependency cycle. No SSH rule exists: instances sit in private
# subnets and have no administrative access (see docs/security.md).

locals {
  # Outbound web traffic of the application tier (OS updates, image pulls)
  app_web_egress_ports = {
    http  = 80
    https = 443
  }
}

# ------------------------------------------------------------------ Load Balancer

resource "aws_security_group" "alb" {
  name        = "${var.name}-alb-sg"
  description = "Load Balancer: HTTP from the Internet, traffic to the application tier only"
  vpc_id      = var.vpc_id

  tags = merge(var.tags, { Name = "${var.name}-alb-sg" })
}

resource "aws_vpc_security_group_ingress_rule" "alb_http" {
  for_each = toset(var.alb_ingress_cidrs)

  security_group_id = aws_security_group.alb.id
  description       = "HTTP from ${each.value}"
  cidr_ipv4         = each.value
  ip_protocol       = "tcp"
  from_port         = 80
  to_port           = 80

  tags = merge(var.tags, { Name = "${var.name}-alb-http-in" })
}

resource "aws_vpc_security_group_egress_rule" "alb_to_app" {
  security_group_id            = aws_security_group.alb.id
  description                  = "Traffic and health checks to the application tier"
  referenced_security_group_id = aws_security_group.app.id
  ip_protocol                  = "tcp"
  from_port                    = var.app_port
  to_port                      = var.app_port

  tags = merge(var.tags, { Name = "${var.name}-alb-to-app" })
}

# ------------------------------------------------------------ Application instances

resource "aws_security_group" "app" {
  name        = "${var.name}-app-sg"
  description = "Application instances: web traffic only from the Load Balancer"
  vpc_id      = var.vpc_id

  tags = merge(var.tags, { Name = "${var.name}-app-sg" })
}

resource "aws_vpc_security_group_ingress_rule" "app_from_alb" {
  security_group_id            = aws_security_group.app.id
  description                  = "Application traffic from the Load Balancer only"
  referenced_security_group_id = aws_security_group.alb.id
  ip_protocol                  = "tcp"
  from_port                    = var.app_port
  to_port                      = var.app_port

  tags = merge(var.tags, { Name = "${var.name}-app-from-alb" })
}

resource "aws_vpc_security_group_egress_rule" "app_web_out" {
  for_each = local.app_web_egress_ports

  security_group_id = aws_security_group.app.id
  description       = "Outbound ${upper(each.key)} (OS updates, image pulls)"
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "tcp"
  from_port         = each.value
  to_port           = each.value

  tags = merge(var.tags, { Name = "${var.name}-app-${each.key}-out" })
}

resource "aws_vpc_security_group_egress_rule" "app_to_db" {
  security_group_id            = aws_security_group.app.id
  description                  = "Database traffic"
  referenced_security_group_id = aws_security_group.db.id
  ip_protocol                  = "tcp"
  from_port                    = var.db_port
  to_port                      = var.db_port

  tags = merge(var.tags, { Name = "${var.name}-app-to-db" })
}

# ----------------------------------------------------------------------- Database

resource "aws_security_group" "db" {
  name        = "${var.name}-db-sg"
  description = "Database: connections only from the application security group"
  vpc_id      = var.vpc_id

  tags = merge(var.tags, { Name = "${var.name}-db-sg" })
}

resource "aws_vpc_security_group_ingress_rule" "db_from_app" {
  security_group_id            = aws_security_group.db.id
  description                  = "Database traffic from the application tier only"
  referenced_security_group_id = aws_security_group.app.id
  ip_protocol                  = "tcp"
  from_port                    = var.db_port
  to_port                      = var.db_port

  tags = merge(var.tags, { Name = "${var.name}-db-from-app" })
}

locals {
  is_mysql = length(regexall("mysql", lower(var.engine))) > 0
  db_port  = var.port > 0 ? var.port : (local.is_mysql ? 3306 : 5432)

  # Если use_aurora = true и передан базовый engine ("postgres" / "mysql"), подставляем соответствующий Aurora engine
  resolved_engine = var.use_aurora ? (
    lower(var.engine) == "postgres" ? "aurora-postgresql" : (
      lower(var.engine) == "mysql" ? "aurora-mysql" : var.engine
    )
  ) : var.engine

  resolved_version = var.engine_version != "" ? var.engine_version : (
    var.use_aurora
    ? (local.is_mysql ? "8.0.mysql_aurora.3.05.2" : "16.4")
    : (local.is_mysql ? "8.0.39" : "16.4")
  )

  resolved_family = var.parameter_group_family != "" ? var.parameter_group_family : (
    var.use_aurora
    ? (local.is_mysql ? "aurora-mysql8.0" : "aurora-postgresql16")
    : (local.is_mysql ? "mysql8.0" : "postgres16")
  )

  # Для PostgreSQL задаем max_connections, log_statement и work_mem; для MySQL — max_connections
  rds_parameters = local.is_mysql ? [
    {
      name         = "max_connections"
      value        = var.max_connections
      apply_method = "pending-reboot"
    }
    ] : [
    {
      name         = "max_connections"
      value        = var.max_connections
      apply_method = "pending-reboot"
    },
    {
      name         = "log_statement"
      value        = var.log_statement
      apply_method = "immediate"
    },
    {
      name         = "work_mem"
      value        = var.work_mem
      apply_method = "immediate"
    }
  ]

  aurora_cluster_parameters = local.is_mysql ? [] : [
    {
      name         = "log_statement"
      value        = var.log_statement
      apply_method = "immediate"
    }
  ]

  aurora_instance_parameters = local.is_mysql ? [
    {
      name         = "max_connections"
      value        = var.max_connections
      apply_method = "pending-reboot"
    }
    ] : [
    {
      name         = "max_connections"
      value        = var.max_connections
      apply_method = "pending-reboot"
    },
    {
      name         = "work_mem"
      value        = var.work_mem
      apply_method = "immediate"
    }
  ]
}

resource "aws_db_subnet_group" "this" {
  name       = "${var.name_prefix}-subnet-group"
  subnet_ids = var.subnet_ids

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-subnet-group"
  })
}

resource "aws_security_group" "this" {
  name        = "${var.name_prefix}-sg"
  description = "Security group for ${var.name_prefix}"
  vpc_id      = var.vpc_id

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-sg"
  })
}

resource "aws_vpc_security_group_ingress_rule" "from_cidr" {
  for_each = toset(var.allowed_cidr_blocks)

  security_group_id = aws_security_group.this.id
  cidr_ipv4         = each.value
  from_port         = local.db_port
  to_port           = local.db_port
  ip_protocol       = "tcp"
  description       = "Allow DB traffic from ${each.value}"
}

resource "aws_vpc_security_group_ingress_rule" "from_sg" {
  for_each = toset(var.allowed_security_group_ids)

  security_group_id            = aws_security_group.this.id
  referenced_security_group_id = each.value
  from_port                    = local.db_port
  to_port                      = local.db_port
  ip_protocol                  = "tcp"
  description                  = "Allow DB traffic from ${each.value}"
}

resource "aws_vpc_security_group_egress_rule" "all" {
  security_group_id = aws_security_group.this.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

resource "aws_db_parameter_group" "rds" {
  count  = var.use_aurora ? 0 : 1
  name   = "${var.name_prefix}-rds-pg"
  family = local.resolved_family

  dynamic "parameter" {
    for_each = local.rds_parameters
    content {
      name         = parameter.value.name
      value        = parameter.value.value
      apply_method = parameter.value.apply_method
    }
  }

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-rds-pg"
  })
}

resource "aws_rds_cluster_parameter_group" "aurora" {
  count  = var.use_aurora ? 1 : 0
  name   = "${var.name_prefix}-aurora-cluster-pg"
  family = local.resolved_family

  dynamic "parameter" {
    for_each = local.aurora_cluster_parameters
    content {
      name         = parameter.value.name
      value        = parameter.value.value
      apply_method = parameter.value.apply_method
    }
  }

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-aurora-cluster-pg"
  })
}

resource "aws_db_parameter_group" "aurora_instance" {
  count  = var.use_aurora ? 1 : 0
  name   = "${var.name_prefix}-aurora-db-pg"
  family = local.resolved_family

  dynamic "parameter" {
    for_each = local.aurora_instance_parameters
    content {
      name         = parameter.value.name
      value        = parameter.value.value
      apply_method = parameter.value.apply_method
    }
  }

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-aurora-db-pg"
  })
}

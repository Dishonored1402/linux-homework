module "vpc" {
  source = "./modules/vpc"

  project_name         = "lesson-db-module"
  vpc_cidr             = var.vpc_cidr
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
  azs                  = var.availability_zones
}

module "rds" {
  source = "./modules/rds"

  name_prefix         = var.db_name_prefix
  use_aurora          = var.use_aurora
  engine              = var.db_engine
  engine_version      = var.db_engine_version
  instance_class      = var.db_instance_class
  multi_az            = var.db_multi_az
  vpc_id              = module.vpc.vpc_id
  subnet_ids          = module.vpc.private_subnet_ids
  allowed_cidr_blocks = [var.vpc_cidr]
  db_name             = var.db_name
  username            = var.db_username
  password            = var.db_password
  max_connections     = var.db_max_connections
  log_statement       = var.db_log_statement
  work_mem            = var.db_work_mem

  tags = {
    Project = "linux-homework"
    Lesson  = "db-module"
  }
}

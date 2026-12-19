# Values are supplied by scripts/bootstrap.sh; never commit backend configuration.
terraform {
  backend "s3" {
    encrypt = true
  }
}

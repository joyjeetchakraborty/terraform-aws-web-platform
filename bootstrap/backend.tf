terraform {
  backend "s3" {
    # bucket and region come from backend.hcl (not committed)
    key          = "bootstrap/terraform.tfstate"
    encrypt      = true
    use_lockfile = true
  }
}

terraform {
  backend "s3" {
    # The bucket name is passed in by the workflow (TF_STATE_BUCKET variable)
    key          = "project03/terraform.tfstate"
    encrypt      = true
    use_lockfile = true # S3 native state locking
  }
}

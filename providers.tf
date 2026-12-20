# Author: Ayomide Olaniran Timothy (@Ayomide9ja)

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = local.common_tags
  }
}

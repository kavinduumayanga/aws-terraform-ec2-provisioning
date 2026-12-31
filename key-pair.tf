resource "aws_key_pair" "terraops-key" {
  key_name   = "terraops-key"
  public_key = file(pathexpand("~/.ssh/terraops.pub"))

  tags = {
    Name = "terraops-key"
  }
}
resource "aws_instance" "terraops-web" {
  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = var.instance_type
  key_name               = aws_key_pair.terraops-key.key_name
  subnet_id              = data.aws_subnets.default.ids[0]
  vpc_security_group_ids = [aws_security_group.terraops-web-sg.id]
  user_data              = file("scripts/web.sh")

  tags = {
    Name = var.instance_name
  }
}
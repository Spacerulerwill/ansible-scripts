```bash
touch .vault-password.txt
chmod 600 .vault-password.txt
openssl rand -base64 24 > .vault-password.txt
cp secrets.template.yaml secrets.yaml
chmod 600 secrets.yaml
ansible-vault encrypt secrets.yaml --vault-password-file .vault-password.txt --encrypt-vault-id default
```
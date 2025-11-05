#!/bin/bash

set -e

echo "=== Déploiement WordPress Simple sur AWS ==="

# Vérification des prérequis
echo "Vérification des prérequis..."
command -v terraform >/dev/null 2>&1 || { echo "❌ Terraform n'est pas installé"; exit 1; }
command -v ansible >/dev/null 2>&1 || { echo "❌ Ansible n'est pas installé"; exit 1; }

echo "1. Déploiement de l'infrastructure avec Terraform..."
cd ../terraform

terraform init
terraform apply -auto-approve

echo "2. Récupération des informations de déploiement..."
SERVER_IP=$(terraform output -raw wordpress_ip)
DB_ENDPOINT=$(terraform output -raw database_endpoint)
DB_PASSWORD=$(terraform output -raw database_password)

cd ..

echo "3. Génération du fichier d'inventory Ansible..."
cat > ansible/inventory.ini << EOF
[wordpress]
wordpress-server ansible_host=$SERVER_IP ansible_user=ubuntu ansible_ssh_private_key_file=../wp-key.pem

[wordpress:vars]
ansible_python_interpreter=/usr/bin/python3
db_username=wordpress
db_password=$DB_PASSWORD
db_endpoint=$DB_ENDPOINT
EOF

echo "4. Attente du démarrage de l'instance..."
echo "⏳ Attente de 30 secondes que l'instance soit prête..."
sleep 30

echo "5. Configuration de WordPress avec Ansible..."
cd ansible

echo "Test de connexion SSH..."
ansible wordpress -m ping -i inventory.ini

echo "Déploiement de WordPress..."
ansible-playbook -i inventory.ini wordpress-playbook.yml

cd ..

echo "🎉 Déploiement terminé avec succès!"
echo ""
echo "🌐 Accédez à WordPress : http://$SERVER_IP"
echo "🔗 URL d'administration : http://$SERVER_IP/wp-admin"
echo ""
echo "📋 Informations de base de données :"
echo "   Endpoint: $DB_ENDPOINT"
echo "   Database: wordpress"
echo "   User: wordpress"
echo "   Password: $DB_PASSWORD"
echo ""
echo "🔑 Connexion SSH : ssh -i wp-key.pem ubuntu@$SERVER_IP"
echo ""
echo "💡 Note : Suivez l'assistant d'installation WordPress pour terminer la configuration"
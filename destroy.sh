#!/bin/bash

echo "=== Nettoyage de l'infrastructure WordPress ==="

cd terraform

echo "Destruction de l'infrastructure..."
terraform destroy -auto-approve

cd ..

echo "Nettoyage des fichiers locaux..."
rm -f wp-key.pem
rm -f ansible/inventory.ini

echo "✅ Nettoyage terminé !"
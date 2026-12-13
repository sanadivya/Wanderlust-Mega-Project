#!/bin/bash

echo "========== BACKEND SCRIPT STARTED =========="
echo "Current directory: $(pwd)"
echo "AWS identity:"
aws sts get-caller-identity
# Set the Instance ID and path to the .env file
INSTANCE_ID="i-0b333e54f38ac3384"

# Retrieve the public IP address of the specified EC2 instance
ipv4_address=$(aws ec2 describe-instances --instance-ids $INSTANCE_ID --query 'Reservations[0].Instances[0].PublicIpAddress' --output text)

# Path to the .env file
file_to_find="../backend/.env.docker"

# Check the current FRONTEND_URL in the .env file
current_url=$(sed -n "4p" $file_to_find)

# Update the .env file if the IP address has changed
if [[ "$current_url" != "FRONTEND_URL=\"http://${ipv4_address}:5173\"" ]]; then
    if [ -f $file_to_find ]; then
        sed -i -e "s|FRONTEND_URL.*|FRONTEND_URL=\"http://${ipv4_address}:5173\"|g" $file_to_find
    else
        echo "ERROR: File not found."
    fi
fi
echo "Updated environment file:"
cat "$file_to_find"

echo "========== FRONTEND UPDATE COMPLETED =========="

# Commit and push the updated file to GitHub
cd ..

git add backend/.env.docker

if ! git diff --cached --quiet; then
    git commit -m "Update frontend URL in backend environment"
    git push origin main
else
    echo "No changes to commit."
fi

echo "========== GITHUB UPDATE COMPLETED =========="

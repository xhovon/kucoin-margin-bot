#!/bin/bash

# Update and upgrade the system
echo "Updating the system..."
sudo apt update && sudo apt upgrade -y

# Install Python 3.9+
echo "Installing Python 3.9+..."
sudo apt install -y python3 python3-venv python3-pip

# Create tradingbot user
echo "Creating user 'tradingbot'..."
sudo adduser --disabled-password --gecos "" tradingbot

# Create a virtual environment
echo "Creating a virtual environment..."
sudo -u tradingbot python3 -m venv ~/tradingbot_env

# Install required packages in the virtual environment
echo "Installing pure Python packages..."
sudo -u tradingbot ~/tradingbot_env/bin/pip install --no-binary :all: -r ./requirements.txt

# Create required directories
echo "Creating required directories..."
mkdir -p ~/kucoin-margin-bot/logs
mkdir -p ~/kucoin-margin-bot/config

# Prompt for .env configuration
echo "Please enter your .env configuration. Press Enter to skip any field."
read -p "API_KEY: " api_key
read -p "API_SECRET: " api_secret
read -p "API_PASSPHRASE: " api_passphrase

# Create .env file
echo "Creating .env file..."
echo "API_KEY=$api_key" > ~/kucoin-margin-bot/.env
echo "API_SECRET=$api_secret" >> ~/kucoin-margin-bot/.env
echo "API_PASSPHRASE=$api_passphrase" >> ~/kucoin-margin-bot/.env

# Create systemd service
echo "Creating systemd service..."
cat <<EOF | sudo tee /etc/systemd/system/kucoin-margin-bot.service
[Unit]
Description=Kucoin Margin Bot Service
After=network.target

[Service]
User=tradingbot
WorkingDirectory=/home/tradingbot/kucoin-margin-bot
Environment="PATH=/home/tradingbot/tradingbot_env/bin"
ExecStart=/home/tradingbot/tradingbot_env/bin/python /home/tradingbot/kucoin-margin-bot/bot.py
Restart=always

[Install]
WantedBy=multi-user.target
EOF

# Enable the service
echo "Enabling systemd service..."
sudo systemctl enable kucoin-margin-bot.service

# Start the service
echo "Starting systemd service..."
sudo systemctl start kucoin-margin-bot.service

echo "Setup complete!"
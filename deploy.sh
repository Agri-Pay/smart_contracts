#!/usr/bin/env bash
# Run from smart_contracts/ directory in Git Bash:
#   bash deploy.sh
set -e

source .env

if [ -z "$PRIVATE_KEY" ] || [ "$PRIVATE_KEY" = "PASTE_YOUR_64_CHAR_PRIVATE_KEY_HERE" ]; then
  echo "ERROR: PRIVATE_KEY not set in .env — export it from MetaMask first."
  exit 1
fi

echo "============================================="
echo " AgriPay Contract Deployment — Sepolia"
echo "============================================="
echo "Deployer: $(cast wallet address --private-key "$PRIVATE_KEY")"
echo "Oracle:   $ORACLE_ADDRESS"
echo ""

# Step 1: Deploy contracts
echo "[1/3] Deploying MockUSDT + CropEscrow..."
forge script script/Deploy.s.sol \
  --tc DeployScript \
  --rpc-url "$RPC_URL" \
  --private-key "$PRIVATE_KEY" \
  --broadcast \
  -vvv

echo ""
echo "[2/3] Funding oracle wallet with 0.005 Sepolia ETH for gas..."
cast send "$ORACLE_ADDRESS" \
  --value 0.005ether \
  --rpc-url "$RPC_URL" \
  --private-key "$PRIVATE_KEY"

echo ""
echo "[3/3] Done!"
echo ""
echo "======================================================"
echo " Next steps:"
echo "======================================================"
echo " 1. Copy the MockUSDT + CropEscrow addresses printed"
echo "    above into:"
echo "    frontends/src/constants/contracts.js"
echo ""
echo " 2. Add these to ml-models/.env:"
echo "    ESCROW_CONTRACT_ADDRESS=<CropEscrow address above>"
echo "    ORACLE_PRIVATE_KEY=$ORACLE_PRIVATE_KEY"
echo "    ORACLE_RPC_URL=$RPC_URL"
echo ""
echo " 3. Run the DB migration in Supabase SQL editor:"
echo "    supabase-backend/migrations/add_funded_payment_status.sql"
echo ""
echo " 4. Rebuild compute backend docker container:"
echo "    cd ml-models && docker compose build compute"
echo "======================================================"

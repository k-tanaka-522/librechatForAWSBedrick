#!/bin/bash

# LibreChat設定ファイル自動生成スクリプト
# Bedrockから利用可能なモデルを取得して設定

set -e

REGION=${AWS_REGION:-us-east-1}

echo "🔍 Bedrockで利用可能なモデルを取得中... (リージョン: $REGION)"

# 利用可能なClaudeモデルを取得
CLAUDE_MODELS=$(aws bedrock list-foundation-models \
  --region "$REGION" \
  --by-provider anthropic \
  --query 'modelSummaries[?contains(modelId, `claude`)].modelId' \
  --output json 2>/dev/null || echo "[]")

# 利用可能なNovaモデルを取得
NOVA_MODELS=$(aws bedrock list-foundation-models \
  --region "$REGION" \
  --by-provider amazon \
  --query 'modelSummaries[?contains(modelId, `nova`)].modelId' \
  --output json 2>/dev/null || echo "[]")

# JSONから改行区切りのリストに変換
CLAUDE_LIST=$(echo "$CLAUDE_MODELS" | jq -r '.[]' 2>/dev/null || echo "")
NOVA_LIST=$(echo "$NOVA_MODELS" | jq -r '.[]' 2>/dev/null || echo "")

# librechat.yaml生成
cat > librechat.yaml <<EOF
# LibreChat Configuration - Auto-generated
# Generated at: $(date)

version: 1.3.1

endpoints:
  bedrock:
    titleModel: "anthropic.claude-3-5-sonnet-20241022-v2:0"
    titleConvo: true
    titleMethod: "completion"
    models:
      default:
EOF

# Claudeモデルを追加
if [ -n "$CLAUDE_LIST" ]; then
  echo "  ✅ Claudeモデル:"
  while IFS= read -r model; do
    if [ -n "$model" ]; then
      echo "      - $model"
      echo "      - $model" >> librechat.yaml
    fi
  done <<< "$CLAUDE_LIST"
fi

# Novaモデルを追加
if [ -n "$NOVA_LIST" ]; then
  echo "  ✅ Amazon Novaモデル:"
  while IFS= read -r model; do
    if [ -n "$model" ]; then
      echo "      - $model"
      echo "      - $model" >> librechat.yaml
    fi
  done <<< "$NOVA_LIST"
fi

# 設定を追加
cat >> librechat.yaml <<EOF
    modelDisplayLabel: "AWS Bedrock"
    region: "$REGION"
    streamRate: 10
EOF

echo ""
echo "✅ librechat.yaml を生成しました"
cat librechat.yaml

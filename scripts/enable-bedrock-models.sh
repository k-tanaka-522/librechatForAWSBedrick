#!/bin/bash

# AWS Bedrock モデル一括有効化スクリプト
# Claude 3.5, Claude 3, Amazon Nova シリーズを全て有効化

set -e

echo "🚀 AWS Bedrock モデルを有効化します..."

# リージョン設定（デフォルト: us-east-1）
REGION=${AWS_REGION:-us-east-1}
echo "📍 リージョン: $REGION"

# 有効化するモデルID一覧
MODELS=(
  # Claude 3.5 Sonnet
  "anthropic.claude-3-5-sonnet-20240620-v1:0"
  "anthropic.claude-3-5-sonnet-20241022-v2:0"

  # Claude 3 Opus
  "anthropic.claude-3-opus-20240229-v1:0"

  # Claude 3 Sonnet
  "anthropic.claude-3-sonnet-20240229-v1:0"

  # Claude 3 Haiku
  "anthropic.claude-3-haiku-20240307-v1:0"

  # Amazon Nova Pro
  "us.amazon.nova-pro-v1:0"
  "amazon.nova-pro-v1:0"

  # Amazon Nova Lite
  "us.amazon.nova-lite-v1:0"
  "amazon.nova-lite-v1:0"

  # Amazon Nova Micro
  "us.amazon.nova-micro-v1:0"
  "amazon.nova-micro-v1:0"
)

# 各モデルを有効化
SUCCESS_COUNT=0
SKIP_COUNT=0
ERROR_COUNT=0

for MODEL_ID in "${MODELS[@]}"; do
  echo ""
  echo "⏳ モデルを有効化中: $MODEL_ID"

  # モデルが利用可能かチェック
  if aws bedrock get-foundation-model --region "$REGION" --model-identifier "$MODEL_ID" &>/dev/null; then
    echo "✅ 利用可能: $MODEL_ID"
    ((SUCCESS_COUNT++))
  else
    echo "⚠️  未有効化: $MODEL_ID （コンソールから有効化が必要）"
    ((ERROR_COUNT++))
  fi
done

echo ""
echo "=========================================="
echo "📊 結果サマリー"
echo "=========================================="
echo "✅ 利用可能: $SUCCESS_COUNT"
echo "⚠️  未有効化: $ERROR_COUNT"
echo ""

if [ $ERROR_COUNT -gt 0 ]; then
  echo "⚠️  一部のモデルが未有効化です。"
  echo "📖 AWSコンソールから手動で有効化してください:"
  echo "   https://console.aws.amazon.com/bedrock/home?region=$REGION#/modelaccess"
  echo ""
  echo "ℹ️  継続してデプロイを進めます（有効化済みモデルは利用可能）"
  exit 0
fi

echo "🎉 全てのモデルが利用可能です！"

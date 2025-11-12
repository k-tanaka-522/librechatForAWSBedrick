# LibreChat on AWS Bedrock

AWS Bedrock（Claude 3.5, Claude 3, Claude 4, Amazon Nova）とLibreChatを自動デプロイするプロジェクトです。

シェルスクリプト一発で、ECS Fargate + ALBの環境が構築され、パブリックURLでLibreChatが利用可能になります。

## 特徴

- ワンコマンドデプロイ（`./deploy.sh`）
- AWS Bedrock全モデル自動検出＆有効化（Claude、Nova）
- **Bedrock Inference Profile IDsを使用**（オンデマンドスループット対応）
- LibreChat公式Dockerイメージ使用
- MongoDB sidecar構成（データベースをコンテナ内で実行）
- パブリック構成（ALB経由でインターネットアクセス可能）
- Terraform管理（インフラをコードで管理）
- セキュリティキー自動生成（JWT_SECRET、JWT_REFRESH_SECRET、CREDS_KEY、CREDS_IV）

## アーキテクチャ

```
インターネット
    │
    ▼
Application Load Balancer (パブリック)
    │
    ▼
ECS Fargate Task
    ├─► LibreChatコンテナ
    │   └─► MongoDB sidecar (localhost:27017)
    │
    └─► AWS Bedrock (Claude/Nova)
```

### 使用サービス

- **ECS Fargate**: LibreChat + MongoDBコンテナ実行（sidecar pattern）
- **ALB**: ロードバランサー
- **VPC**: ネットワーク（パブリックサブネット × 2AZ）
- **AWS Bedrock**: AI モデル（Claude 4, Claude 3.7, Claude 3.5 Sonnet, Claude 3 Opus/Sonnet/Haiku, Nova Premier/Pro/Lite/Micro）

## 前提条件

### 必須ツール

- [AWS CLI](https://aws.amazon.com/cli/)
- [Terraform](https://www.terraform.io/downloads) (>= 1.0)
- Bash (Git Bash可能)
- OpenSSL

### AWS要件

- AWSアカウント
- AWS CLI認証設定済み（`aws configure`）
- 適切なIAM権限（ECS、RDS、VPC、Bedrock等）

## クイックスタート

### 1. リポジトリをクローン

```bash
git clone <このリポジトリURL>
cd LibreForAWS
```

### 2. デプロイ実行

```bash
chmod +x deploy.sh
./deploy.sh
```

このスクリプトは以下を自動実行します：

1. 必須ツールのチェック
2. AWS認証情報の確認
3. Bedrockモデルの有効化（対話式）
4. LibreChat設定ファイル生成（利用可能なBedrockモデルを自動検出）
5. セキュリティキーの自動生成
6. Terraform変数ファイル作成
7. Terraformでインフラ構築

### 3. アクセス

デプロイ完了後、表示されるALB URLにブラウザでアクセス：

```
http://librechat-bedrock-alb-XXXXXXXXXX.us-east-1.elb.amazonaws.com
```

## Bedrockモデルの有効化

デプロイ時に自動で有効化されますが、手動で実行する場合：

```bash
chmod +x scripts/enable-bedrock-models.sh
./scripts/enable-bedrock-models.sh
```

自動検出される主なモデル（リージョンにより異なります）：

- Claude 4.0 (Sonnet)
- Claude 3.7 (Sonnet)
- Claude 3.5 Sonnet (v1, v2)
- Claude 3 Opus, Sonnet, Haiku
- Amazon Nova Premier
- Amazon Nova Pro, Lite, Micro

## ディレクトリ構成

```
LibreForAWS/
├── deploy.sh                              # メインデプロイスクリプト
├── scripts/
│   ├── enable-bedrock-models.sh          # Bedrockモデル有効化
│   └── generate-librechat-config.sh      # LibreChat設定自動生成
├── terraform/
│   ├── main.tf                           # メインインフラ定義
│   ├── variables.tf                      # 変数定義
│   ├── outputs.tf                        # 出力値
│   └── terraform.tfvars (自動生成)       # 変数設定
└── README.md
```

## 便利なコマンド

### ECSタスクの状態確認

```bash
aws ecs describe-services \
  --cluster librechat-bedrock-cluster \
  --services librechat-bedrock-service \
  --region us-east-1
```

### ログ確認

```bash
aws logs tail /ecs/librechat-bedrock --follow --region us-east-1
```

### インフラ削除

使い終わったら、リソースを削除してコストを節約：

```bash
cd terraform
terraform destroy
```

## カスタマイズ

### リージョン変更

```bash
export AWS_REGION=ap-northeast-1  # 東京リージョン
./deploy.sh
```

### ECSリソース変更

[terraform/variables.tf](terraform/variables.tf) を編集：

```hcl
variable "ecs_task_cpu" {
  default = "2048"  # 2 vCPU
}

variable "ecs_task_memory" {
  default = "4096"  # 4 GB
}
```

## トラブルシューティング

### デプロイが失敗する

1. AWS認証情報を確認：`aws sts get-caller-identity`
2. IAM権限を確認（ECS、RDS、VPC作成権限が必要）
3. リージョンのサービスクォータを確認

### LibreChatにアクセスできない

1. ECSタスクが起動しているか確認
2. セキュリティグループの設定を確認
3. ALBのヘルスチェックを確認

### Bedrockモデルが使えない

1. モデルが有効化されているか確認：
   ```bash
   aws bedrock list-foundation-models --region us-east-1
   ```
2. 手動で有効化：
   ```bash
   ./scripts/enable-bedrock-models.sh
   ```
3. AWSコンソールから手動有効化：
   https://console.aws.amazon.com/bedrock/home#/modelaccess

### "Model not found" または "on-demand throughput isn't supported" エラー

**重要**: AWS BedrockをLibreChatで使用する場合、直接のモデルID（例: `anthropic.claude-3-5-sonnet-20241022-v2:0`）ではなく、**Inference Profile ID**（例: `us.anthropic.claude-3-5-sonnet-20241022-v2:0`）を使用する必要があります。

Inference Profile IDsを取得：
```bash
aws bedrock list-inference-profiles --region us-east-1
```

現在の設定例（`terraform/terraform.tfvars`）：
```hcl
bedrock_models = "us.anthropic.claude-3-5-sonnet-20241022-v2:0,us.anthropic.claude-3-5-sonnet-20240620-v1:0,us.anthropic.claude-3-opus-20240229-v1:0,us.anthropic.claude-3-haiku-20240307-v1:0,us.amazon.nova-premier-v1:0"
```

### MongoDBデータが消える

現在の構成ではMongoDBはECSタスク内のsidecarコンテナとして実行されており、タスク再起動時にデータは失われます。

**解決策**:
- EFS（Elastic File System）をマウントしてデータ永続化
- Amazon DocumentDBに移行
- 開発・テスト用途では現状のままでも問題なし

## コスト見積もり

月額概算（us-east-1, 24時間稼働の場合）：

- ECS Fargate (1 vCPU, 4GB): ~$35
- ALB: ~$20
- データ転送: 従量制

**合計: 約$55-60/月**

停止時はECSタスクを止めることでコストを削減できます。MongoDBはコンテナ内で実行されるため、RDSコストは不要です。

## 検証済み動作環境

- リージョン: us-east-1
- デプロイ成功: ✅
- LibreChat起動: ✅
- Bedrock連携: ✅
- 動作確認済みモデル:
  - Claude 3.5 Sonnet v2 (`us.anthropic.claude-3-5-sonnet-20241022-v2:0`)
  - Claude 3.5 Sonnet v1 (`us.anthropic.claude-3-5-sonnet-20240620-v1:0`)
  - Claude 3 Opus (`us.anthropic.claude-3-opus-20240229-v1:0`)
  - Claude 3 Haiku (`us.anthropic.claude-3-haiku-20240307-v1:0`)
  - Amazon Nova Premier (`us.amazon.nova-premier-v1:0`)

## 今後の拡張予定

- データ永続化（EFS or DocumentDB）
- プライベートサブネット構成
- HTTPS対応（ACM証明書）
- RAG統合（Amazon Bedrock Knowledge Base）
- MCP（Model Context Protocol）連携
- 自動スケーリング設定
- CloudFront CDN統合

## ライセンス

MIT License

## 参考リンク

- [LibreChat公式ドキュメント](https://www.librechat.ai/docs)
- [AWS Bedrock](https://aws.amazon.com/bedrock/)
- [Terraform AWS Provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)

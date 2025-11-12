# 変数定義

variable "project_name" {
  description = "プロジェクト名"
  type        = string
  default     = "librechat-bedrock"
}

variable "aws_region" {
  description = "AWSリージョン"
  type        = string
  default     = "us-east-1"
}

variable "environment" {
  description = "環境名"
  type        = string
  default     = "production"
}

variable "vpc_cidr" {
  description = "VPC CIDR"
  type        = string
  default     = "10.0.0.0/16"
}

variable "availability_zones" {
  description = "利用するアベイラビリティゾーン"
  type        = list(string)
  default     = ["us-east-1a", "us-east-1b"]
}

variable "db_name" {
  description = "データベース名"
  type        = string
  default     = "librechat"
}

variable "db_username" {
  description = "データベースユーザー名"
  type        = string
  default     = "librechat_admin"
}

variable "db_password" {
  description = "データベースパスワード"
  type        = string
  sensitive   = true
  default     = ""  # deploy.shで自動生成
}

variable "librechat_image" {
  description = "LibreChat Dockerイメージ"
  type        = string
  default     = "ghcr.io/danny-avila/librechat:latest"
}

variable "ecs_task_cpu" {
  description = "ECSタスクCPU"
  type        = string
  default     = "1024"  # 1 vCPU
}

variable "ecs_task_memory" {
  description = "ECSタスクメモリ"
  type        = string
  default     = "4096"  # 4 GB (LibreChat + MongoDB)
}

variable "ecs_desired_count" {
  description = "ECSタスク数"
  type        = number
  default     = 1
}

variable "jwt_secret" {
  description = "JWT署名用のシークレット"
  type        = string
  sensitive   = true
  default     = ""  # deploy.shで自動生成
}

variable "jwt_refresh_secret" {
  description = "JWTリフレッシュトークン署名用のシークレット"
  type        = string
  sensitive   = true
  default     = ""  # deploy.shで自動生成
}

variable "creds_key" {
  description = "認証情報暗号化キー"
  type        = string
  sensitive   = true
  default     = ""  # deploy.shで自動生成
}

variable "creds_iv" {
  description = "認証情報暗号化IV"
  type        = string
  sensitive   = true
  default     = ""  # deploy.shで自動生成
}

variable "bedrock_models" {
  description = "Bedrockモデルリスト（カンマ区切り）"
  type        = string
  default     = ""  # deploy.shで自動取得
}

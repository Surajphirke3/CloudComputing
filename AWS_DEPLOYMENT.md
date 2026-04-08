# AWS Deployment Plan for Startup Workspace

## Overview
Deploy the Next.js 16 + MongoDB Atlas application to AWS using **AWS Amplify** (recommended) or **ECS Fargate** (for containerized deployment).

---

## Deployment Architecture Options

### Option 1: AWS Amplify (Recommended - Serverless)
```
┌─────────────────────────────────────────────────────────────────┐
│                         AWS AMPLIFY                            │
│  ┌──────────────┐  ┌──────────────┐  ┌─────────────────────┐  │
│  │   Hosting    │  │   Build      │  │  Serverless SSR     │  │
│  │  (CloudFront)│  │  (Amplify)   │  │  (Lambda@Edge)      │  │
│  └──────────────┘  └──────────────┘  └─────────────────────┘  │
└──────────────────────────────┬──────────────────────────────────┘
                               │ HTTPS
┌──────────────────────────────▼──────────────────────────────────┐
│                      EXTERNAL SERVICES                          │
│  ┌───────────────────┐          ┌─────────────────────────────┐ │
│  │   MongoDB Atlas   │          │      Groq AI API            │ │
│  │  (Cloud Database) │          │   (LLM Inference)           │ │
│  └───────────────────┘          └─────────────────────────────┘ │
└─────────────────────────────────────────────────────────────────┘
```

### Option 2: ECS Fargate (Containerized)
```
┌─────────────────────────────────────────────────────────────────┐
│                      AWS VPC / ECS FARGATE                      │
│  ┌───────────────────────────────────────────────────────────┐  │
│  │  ECS Cluster (Fargate)                                     │  │
│  │  ┌─────────────┐  ┌─────────────┐  ┌───────────────────┐  │  │
│  │  │   Task 1    │  │   Task 2    │  │  Application LB   │  │  │
│  │  │ (Next.js)   │  │ (Next.js)   │  │    (ALB)          │  │  │
│  │  └─────────────┘  └─────────────┘  └───────────────────┘  │  │
│  └───────────────────────────────────────────────────────────┘  │
└──────────────────────────────┬──────────────────────────────────┘
                               │
┌──────────────────────────────▼──────────────────────────────────┐
│                      EXTERNAL SERVICES                          │
│  ┌───────────────────┐          ┌─────────────────────────────┐ │
│  │   MongoDB Atlas   │          │      Groq AI API            │ │
│  │  (Cloud Database) │          │   (LLM Inference)           │ │
│  └───────────────────┘          └─────────────────────────────┘ │
└─────────────────────────────────────────────────────────────────┘
```

---

## Prerequisites

### Required Accounts & Services
- [ ] AWS Account with appropriate permissions
- [ ] MongoDB Atlas cluster (already configured)
- [ ] Groq API key (already configured)
- [ ] Domain name (optional, for custom domain)

### Local Requirements
- [ ] AWS CLI installed and configured (`aws configure`)
- [ ] Amplify CLI installed (`npm install -g @aws-amplify/cli`)
- [ ] Docker installed (if using ECS option)

---

## Step-by-Step Deployment Guide

### Phase 1: Environment Setup (30 mins)

#### 1.1 Configure Environment Variables in AWS
```bash
# Create .env.production with production values
NEXTAUTH_URL=https://your-domain.com
NEXT_PUBLIC_APP_URL=https://your-domain.com
MONGODB_URI=mongodb+srv://prod-user:password@cluster.mongodb.net/startup-workspace
NEXTAUTH_SECRET=your-production-secret
GROQ_API_KEY=gsk_your_production_key
```

#### 1.2 Update Next.js Config for Static Export (if needed)
```typescript
// next.config.ts
const nextConfig = {
  output: 'standalone', // For containerized deployment
  // OR
  // output: 'export',  // For static hosting (limited)
  images: {
    unoptimized: true, // Required for static export
  },
}
```

---

### Phase 2: AWS Amplify Deployment (Recommended) (45 mins)

#### 2.1 Initialize Amplify Project
```bash
# Install Amplify CLI globally
npm install -g @aws-amplify/cli

# Configure AWS credentials
amplify configure

# Initialize Amplify in project
amplify init
# ? Enter a name for the project: startup-workspace
# ? Initialize the project with the above configuration? Yes
# ? Select the authentication method: AWS profile
# ? Please choose the profile you want to use: default
```

#### 2.2 Add Hosting
```bash
amplify add hosting
# ? Select the plugin module to execute: Hosting with Amplify Console (Managed hosting with custom domains, Continuous deployment)
# ? Choose a type: Manual deployment
# OR
# ? Choose a type: Continuous deployment (Git-based)
```

#### 2.3 Set Environment Variables in Amplify Console
1. Go to AWS Amplify Console
2. Select your app
3. Navigate to **Environment variables**
4. Add all variables from `.env.production`:
   - `MONGODB_URI`
   - `NEXTAUTH_SECRET`
   - `NEXTAUTH_URL`
   - `GROQ_API_KEY`
   - `NEXT_PUBLIC_APP_URL`

#### 2.4 Configure Build Settings
```yaml
# amplify.yml (create in project root)
version: 1
frontend:
  phases:
    preBuild:
      commands:
        - npm ci
    build:
      commands:
        - npm run build
  artifacts:
    baseDirectory: .next
    files:
      - '**/*'
  cache:
    paths:
      - node_modules/**/*
      - .next/cache/**/*
```

#### 2.5 Deploy
```bash
amplify publish
```

---

### Phase 3: ECS Fargate Deployment (Alternative) (90 mins)

#### 3.1 Create Dockerfile
```dockerfile
# Dockerfile
FROM node:20-alpine AS base

# Install dependencies only when needed
FROM base AS deps
RUN apk add --no-cache libc6-compat
WORKDIR /app

COPY package.json package-lock.json* ./
RUN npm ci

# Rebuild the source code only when needed
FROM base AS builder
WORKDIR /app
COPY --from=deps /app/node_modules ./node_modules
COPY . .

# Set environment variables for build
ENV NEXT_TELEMETRY_DISABLED 1
ENV NODE_ENV production

RUN npm run build

# Production image, copy all the files and run next
FROM base AS runner
WORKDIR /app

ENV NODE_ENV production
ENV NEXT_TELEMETRY_DISABLED 1

RUN addgroup --system --gid 1001 nodejs
RUN adduser --system --uid 1001 nextjs

COPY --from=builder /app/public ./public

# Set the correct permission for prerender cache
RUN mkdir .next
RUN chown nextjs:nodejs .next

# Automatically leverage output traces to reduce image size
COPY --from=builder --chown=nextjs:nodejs /app/.next/standalone ./
COPY --from=builder --chown=nextjs:nodejs /app/.next/static ./.next/static

USER nextjs

EXPOSE 3000

ENV PORT 3000
ENV HOSTNAME "0.0.0.0"

CMD ["node", "server.js"]
```

#### 3.2 Update next.config.ts for Standalone Output
```typescript
import type { NextConfig } from "next";

const nextConfig: NextConfig = {
  output: 'standalone',
  images: {
    unoptimized: true,
  },
};

export default nextConfig;
```

#### 3.3 Create ECS Task Definition
```json
{
  "family": "startup-workspace",
  "networkMode": "awsvpc",
  "requiresCompatibilities": ["FARGATE"],
  "cpu": "512",
  "memory": "1024",
  "executionRoleArn": "arn:aws:iam::ACCOUNT_ID:role/ecsTaskExecutionRole",
  "containerDefinitions": [
    {
      "name": "startup-workspace",
      "image": "YOUR_ECR_REPO_URI:latest",
      "portMappings": [
        {
          "containerPort": 3000,
          "protocol": "tcp"
        }
      ],
      "environment": [
        { "name": "NODE_ENV", "value": "production" }
      ],
      "secrets": [
        { "name": "MONGODB_URI", "valueFrom": "arn:aws:ssm:region:account:parameter/MONGODB_URI" },
        { "name": "NEXTAUTH_SECRET", "valueFrom": "arn:aws:ssm:region:account:parameter/NEXTAUTH_SECRET" },
        { "name": "GROQ_API_KEY", "valueFrom": "arn:aws:ssm:region:account:parameter/GROQ_API_KEY" }
      ],
      "logConfiguration": {
        "logDriver": "awslogs",
        "options": {
          "awslogs-group": "/ecs/startup-workspace",
          "awslogs-region": "us-east-1",
          "awslogs-stream-prefix": "ecs"
        }
      }
    }
  ]
}
```

#### 3.4 Deployment Scripts
```bash
#!/bin/bash
# deploy-ecs.sh

# Build and push to ECR
aws ecr get-login-password --region us-east-1 | docker login --username AWS --password-stdin ACCOUNT_ID.dkr.ecr.us-east-1.amazonaws.com

docker build -t startup-workspace .
docker tag startup-workspace:latest ACCOUNT_ID.dkr.ecr.us-east-1.amazonaws.com/startup-workspace:latest
docker push ACCOUNT_ID.dkr.ecr.us-east-1.amazonaws.com/startup-workspace:latest

# Update ECS service
aws ecs update-service --cluster startup-workspace --service startup-workspace-service --force-new-deployment
```

---

### Phase 4: MongoDB Atlas Configuration (15 mins)

#### 4.1 Network Access
1. Go to MongoDB Atlas → Network Access
2. For Amplify: Allow access from anywhere (`0.0.0.0/0`) or use AWS VPC Peering
3. For ECS: Add ECS security group or use VPC Peering

#### 4.2 Database User
1. Create a dedicated production database user
2. Use strong, random password
3. Grant appropriate permissions (readWrite)

---

### Phase 5: Domain & SSL Configuration (20 mins)

#### 5.1 Route 53 (Custom Domain)
1. Register or transfer domain to Route 53
2. Create hosted zone
3. Update Amplify/ALB with custom domain

#### 5.2 SSL Certificate (ACM)
1. Request certificate in AWS Certificate Manager
2. Validate via DNS or Email
3. Attach to CloudFront (Amplify) or ALB (ECS)

---

## Post-Deployment Checklist

### Verification Steps
- [ ] Application loads without errors
- [ ] Authentication (login/register) works
- [ ] Database connections successful
- [ ] AI chat (Groq) responds correctly
- [ ] All API endpoints functional
- [ ] Images and static assets load
- [ ] Real-time features work (if applicable)

### Monitoring Setup
- [ ] Enable CloudWatch logs
- [ ] Set up CloudWatch alarms for errors
- [ ] Configure X-Ray tracing (optional)
- [ ] Set up budget alerts in AWS Billing

### Security Hardening
- [ ] Rotate all secrets/keys for production
- [ ] Enable AWS WAF (Web Application Firewall)
- [ ] Configure security headers in Next.js
- [ ] Enable MongoDB Atlas IP allowlist
- [ ] Review IAM permissions (principle of least privilege)

---

## Cost Estimates (Monthly)

### AWS Amplify (Serverless)
| Service | Estimated Cost |
|---------|---------------|
| Amplify Hosting | $0.15/GB served + $0.02/build minute |
| Build minutes (~100 builds) | ~$2-5 |
| Data Transfer | Variable |
| **Total (small-medium traffic)** | **$10-50** |

### ECS Fargate (Containerized)
| Service | Estimated Cost |
|---------|---------------|
| Fargate (1 vCPU, 2GB RAM) | ~$30-40/month |
| ALB | ~$16/month + LCU |
| Data Transfer | Variable |
| CloudWatch Logs | ~$1-5 |
| **Total (single instance)** | **$50-70** |

---

## Rollback Plan

1. **Amplify**: Revert to previous build in Amplify Console
2. **ECS**: Update service to use previous task definition revision
3. **Database**: Ensure backup snapshots exist in MongoDB Atlas

---

## Troubleshooting

### Common Issues
| Issue | Solution |
|-------|----------|
| Build fails | Check Node.js version (use 18+) |
| Environment variables not loading | Verify in AWS Console, redeploy |
| MongoDB connection timeout | Check Atlas IP allowlist |
| 502 Bad Gateway | Check container health checks |
| Static assets 404 | Verify `output: 'export'` or `unoptimized: true` |

---

## Files to Create

1. `amplify.yml` - Amplify build configuration
2. `Dockerfile` - Container definition (for ECS)
3. `.dockerignore` - Docker build exclusions
4. `task-definition.json` - ECS task configuration
5. `deploy-ecs.sh` - Deployment script

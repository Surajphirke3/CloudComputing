# AWS Deployment Prompts for Startup Workspace

## Quick Start Prompts

Use these prompts with your AI assistant to get help with specific deployment tasks.

---

### 1. Initial Setup & Assessment

```
I need to deploy a Next.js 16 application to AWS. Here's my project:

**Project**: Startup Workspace (Next.js 16 + MongoDB + NextAuth + Groq AI)
**Current State**: Local development working
**Database**: MongoDB Atlas (cloud)
**Target**: AWS production deployment

Please:
1. Analyze my project structure and dependencies
2. Recommend the best AWS deployment option (Amplify vs ECS vs other)
3. List all prerequisites I need to prepare
4. Identify potential deployment blockers

Key files to review:
- package.json (dependencies)
- next.config.ts
- src/lib/mongodb/client.ts
- src/lib/auth/options.ts
- src/lib/ai/groq.ts
```

---

### 2. AWS Amplify Deployment

```
Help me deploy my Next.js 16 app to AWS Amplify.

**Project**: Startup Workspace
**Key requirements**:
- Server-side rendering (Next.js App Router)
- Environment variables: MONGODB_URI, NEXTAUTH_SECRET, NEXTAUTH_URL, GROQ_API_KEY, NEXT_PUBLIC_APP_URL
- Build command: npm run build
- Start command: npm start

Please provide:
1. Step-by-step Amplify CLI commands
2. amplify.yml build configuration
3. How to set environment variables in Amplify Console
4. Handling NextAuth.js in serverless environment
5. Common issues and solutions for Next.js 16 on Amplify
```

---

### 3. Containerization (Docker + ECS)

```
I want to containerize my Next.js 16 application for AWS ECS Fargate.

**Project**: Startup Workspace
**Node version**: 20
**Output mode**: standalone (next.config.ts)

Please create:
1. Optimized Dockerfile for Next.js 16 with multi-stage build
2. .dockerignore file
3. docker-compose.yml for local testing
4. ECS task definition JSON
5. CI/CD pipeline script for building and deploying to ECR + ECS
6. Instructions for storing secrets in AWS Systems Manager Parameter Store
```

---

### 4. Environment Variables & Secrets Management

```
I need to manage environment variables for AWS deployment.

**Current .env.local variables**:
- MONGODB_URI (database connection)
- NEXTAUTH_SECRET (JWT signing)
- NEXTAUTH_URL (app URL)
- GROQ_API_KEY (AI service)
- NEXT_PUBLIC_APP_URL (public URL)

**Target**: Production deployment on AWS

Please provide:
1. How to securely store these in AWS (SSM Parameter Store vs Secrets Manager)
2. IAM policies needed to access secrets
3. Code changes to load secrets from AWS
4. Scripts to sync local .env with AWS
5. Best practices for rotating secrets
```

---

### 5. MongoDB Atlas Configuration for AWS

```
I need to configure MongoDB Atlas for AWS deployment.

**Current setup**:
- MongoDB Atlas cluster running
- Local development works
- Using Mongoose ODM

**AWS Options**:
- AWS Amplify (serverless functions)
- ECS Fargate (containers in VPC)

Please provide:
1. Network Access configuration for each AWS option
2. VPC peering setup (if needed)
3. Private endpoint configuration
4. Connection string security best practices
5. MongoDB Atlas IP allowlist configuration
6. How to test connectivity before deployment
```

---

### 6. Domain & SSL Setup (Route 53 + ACM)

```
I want to set up a custom domain with SSL for my AWS deployment.

**Domain**: example.com (registered elsewhere or in Route 53)
**Target**: AWS Amplify OR Application Load Balancer (ECS)

Please provide:
1. Step-by-step Route 53 hosted zone setup
2. ACM certificate request and validation
3. DNS record configuration for Amplify
4. DNS record configuration for ALB
5. How to handle apex domain (example.com) vs www
6. SSL redirect configuration (HTTP to HTTPS)
7. Troubleshooting common SSL issues
```

---

### 7. CI/CD Pipeline Setup

```
I want to automate deployment with Git-based CI/CD.

**Repository**: GitHub
**Target**: AWS
**Preferred approach**: GitHub Actions OR AWS CodePipeline

**Requirements**:
- Run tests on PR
- Build and deploy on merge to main
- Handle environment variables
- Rollback capability

Please provide:
1. GitHub Actions workflow YAML for AWS deployment
2. Alternative: AWS CodePipeline setup
3. Branch-based deployments (dev, staging, prod)
4. Deployment notifications (Slack/Email)
5. Automated rollback triggers
```

---

### 8. Monitoring & Logging Setup

```
I need monitoring and logging for my AWS deployment.

**Application**: Next.js 16 on AWS
**Services**: Amplify OR ECS

Please provide:
1. CloudWatch log group configuration
2. CloudWatch alarms for critical metrics (errors, latency)
3. X-Ray tracing setup for Next.js
4. MongoDB Atlas monitoring integration
5. Dashboard creation in CloudWatch
6. Alert configuration (email/SMS)
7. Log retention policies
```

---

### 9. Security Hardening

```
I want to secure my AWS deployment.

**Application**: Startup Workspace (Next.js, MongoDB, NextAuth)
**Current concerns**:
- API keys in environment variables
- Database connections
- Authentication security
- DDoS protection

Please provide:
1. AWS WAF configuration for common attacks
2. Security headers for Next.js (CSP, HSTS, etc.)
3. MongoDB Atlas security checklist
4. IAM least-privilege policies
5. NextAuth.js security best practices for production
6. AWS Shield / AWS WAF pricing and setup
```

---

### 10. Cost Optimization

```
I want to optimize costs for my AWS deployment.

**Current estimate**: $50-100/month
**Traffic**: Small startup (100-1000 users)
**Services**: Next.js, MongoDB Atlas, AI API calls

Please provide:
1. Right-sizing recommendations (CPU/Memory)
2. Reserved capacity vs On-demand analysis
3. Data transfer cost reduction
4. CloudFront caching strategies (if applicable)
5. MongoDB Atlas tier optimization
6. AWS credits and startup programs
7. Cost monitoring and budgeting setup
```

---

### 11. Troubleshooting Common Issues

```
Help me troubleshoot AWS deployment issues.

**Common problems**:
- Build failures in Amplify
- Container won't start in ECS
- Environment variables not loading
- 502 Bad Gateway errors
- Static files not found
- API routes returning 404
- NextAuth session issues
- MongoDB connection timeouts

Please provide:
1. Diagnostic commands and tools
2. CloudWatch log queries
3. Common error patterns and solutions
4. Debugging steps for each issue
5. How to capture and analyze logs locally
```

---

### 12. Migration from Vercel to AWS

```
I'm migrating from Vercel to AWS.

**Current**: Deployed on Vercel
**Target**: AWS (Amplify or ECS)
**Application**: Next.js 16 with App Router

**Concerns**:
- Feature parity between Vercel and AWS
- Edge functions compatibility
- Image optimization
- ISR (Incremental Static Regeneration)

Please provide:
1. Feature comparison: Vercel vs AWS Amplify
2. What works and what doesn't
3. Code changes needed for AWS compatibility
4. Image optimization alternatives
5. ISR workarounds if not supported
6. Migration checklist and rollback plan
```

---

## Usage Tips

1. **Copy the prompt** that matches your current task
2. **Paste into your AI assistant** (Claude, ChatGPT, etc.)
3. **Add specific details** about your setup
4. **Review the output** and ask follow-up questions
5. **Test incrementally** - don't apply all changes at once

---

## Additional Context to Provide

For best results, always include:

- Node.js version: `node --version`
- Next.js version: Check package.json
- Current hosting status
- Approximate traffic expectations
- Budget constraints
- Team size (solo vs team)
- DevOps experience level

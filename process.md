# AWS Deployment - Step by Step Process (For Beginners)

## ⚠️ Prerequisites

Before you start, make sure you have:
- [ ] An AWS account (free tier works fine)
- [ ] This project open in your code editor
- [ ] Your code pushed to GitHub
- [ ] Your `.env.local` file configured and working locally

**Estimated Time:** 1-2 hours for first deployment  
**Difficulty:** Beginner-friendly (no AWS knowledge required)

---

## Step 1: Create an AWS Account (10 mins)

### 1.1 Sign Up
1. Go to https://aws.amazon.com
2. Click **"Create an AWS Account"** (orange button, top right)
3. Enter your email and create a password
4. Fill in your personal information
5. Enter credit card (you won't be charged for free tier usage)
6. Verify your phone number (they'll call or text you a code)
7. Select **"Basic Support - Free"** plan

### 1.2 Sign In
1. Go to https://console.aws.amazon.com
2. Enter your email and password
3. You're now in the AWS Management Console

---

## Step 2: Prepare Your Project (15 mins)

### 2.1 Check Your Code is Ready
```bash
# Run these commands in your terminal
cd d:\ccproject\Workspaces

# Make sure everything works locally
npm run build
```

If you see errors, fix them before continuing.

### 2.2 Push to GitHub
```bash
# Make sure all your code is committed
git add .
git commit -m "Ready for AWS deployment"

# Push to GitHub
git push origin main
```

### 2.3 Verify Environment Variables
Make sure your `.env.local` file has these values (it should already work locally):
- `MONGODB_URI`
- `NEXTAUTH_SECRET`
- `NEXTAUTH_URL`
- `GROQ_API_KEY`
- `NEXT_PUBLIC_APP_URL`

---

## Step 3: Deploy Using AWS Amplify (Recommended for Beginners) (30 mins)

AWS Amplify is the easiest way to deploy Next.js apps. It handles everything automatically.

### 3.1 Open AWS Amplify Console
1. In AWS Console, type **"Amplify"** in the search bar at the top
2. Click **"AWS Amplify"** from the dropdown
3. Click the orange button: **"Get Started"** or **"Create new app"**

### 3.2 Connect Your GitHub Repository
1. Click **"GitHub"** as your repository provider
2. A popup will ask to authorize AWS Amplify - click **"Authorize AWS Amplify"**
3. Select your GitHub username/organization from the dropdown
4. Select the **"Workspaces"** repository (or whatever your repo is called)
5. Click **"Next"**

### 3.3 Configure Build Settings
You'll see a form with these fields:

**App name:** `startup-workspace` (or whatever you want)

**Environment variables:** Click **"Add environment variable"** button 5 times and add:

| Name | Value (copy from your `.env.local`) |
|------|-------------------------------------|
| `MONGODB_URI` | your-mongodb-connection-string |
| `NEXTAUTH_SECRET` | your-secret-key |
| `NEXTAUTH_URL` | leave blank for now (we'll update after first deploy) |
| `GROQ_API_KEY` | your-groq-api-key |
| `NEXT_PUBLIC_APP_URL` | leave blank for now |

**Build settings:** This should be auto-detected, but verify:
- Build command: `npm run build`
- Start command: `npm start`

Click **"Next"** then **"Save and deploy"**

### 3.4 Wait for First Deployment
1. You'll see a screen with progress bars
2. Wait for all checks to turn green (2-5 minutes)
3. Once done, you'll see a URL like: `https://main-xxx.amplifyapp.com`
4. **Click the URL** - your app is now live!

### 3.5 Update URLs (Important!)
Your app is deployed but authentication won't work yet because URLs are wrong.

1. Go back to Amplify Console
2. Click your app name
3. Click **"Hosting"** → **"Environment variables"** on left sidebar
4. Find `NEXTAUTH_URL` and click **"Edit"**
5. Change value to your actual Amplify URL (e.g., `https://main-xxx.amplifyapp.com`)
6. Do the same for `NEXT_PUBLIC_APP_URL`
7. Click **"Save"**

### 3.6 Redeploy
1. Go to **"Hosting"** → **"Build history"**
2. Click **"Redeploy this version"** button
3. Wait 2-3 minutes for redeployment
4. Test your app again - authentication should now work!

---

## Step 4: Configure MongoDB Atlas for AWS (10 mins)

Your app is deployed but might not connect to MongoDB yet. You need to allow AWS to access your database.

### 4.1 Open MongoDB Atlas
1. Go to https://cloud.mongodb.com
2. Sign in to your account
3. Select your cluster

### 4.2 Allow AWS Access
1. Click **"Network Access"** in the left sidebar
2. Click **"Add IP Address"** button (green button, top right)
3. Click **"Allow Access from Anywhere"** (for Amplify deployments)
4. Click **"Confirm"**

**⚠️ Security Note:** "Allow from Anywhere" is needed for Amplify because AWS Amplify uses dynamic IPs. For better security, consider AWS ECS deployment (more advanced).

### 4.3 Test Database Connection
1. Open your deployed app URL
2. Try to log in or register
3. If it works, database is connected!
4. If you get errors, check your `MONGODB_URI` in Amplify environment variables

---

## Step 5: Add a Custom Domain (Optional) (20 mins)

Instead of `xxx.amplifyapp.com`, you can use `yourdomain.com`.

### 5.1 Buy a Domain (if you don't have one)
1. In AWS Console, search for **"Route 53"**
2. Click **"Route 53"**
3. Click **"Register domain"**
4. Search for your desired domain name
5. Add to cart and complete purchase ($10-15/year typically)
6. Wait for registration to complete (can take minutes to hours)

### 5.2 Connect Domain to Amplify
1. In Amplify Console, click your app
2. Click **"Domain management"** in left sidebar
3. Click **"Add domain"**
4. Select your domain from dropdown
5. Click **"Configure domain"**

**Configure DNS:**
1. You'll see DNS instructions
2. If using Route 53, click **"Create records in Route 53"** - it's automatic!
3. Wait 5-15 minutes for DNS to propagate
4. Your custom domain will show "Available" when ready

### 5.3 Update Environment Variables
Don't forget to update your URLs!

1. Go to Amplify → Environment variables
2. Update `NEXTAUTH_URL` to `https://yourdomain.com`
3. Update `NEXT_PUBLIC_APP_URL` to `https://yourdomain.com`
4. Redeploy

---

## Step 6: Set Up SSL/HTTPS (Automatic)

Good news: **Amplify automatically handles SSL certificates!**

You don't need to do anything. Your site will have `https://` automatically.

To verify:
1. Visit your site
2. Look for the lock icon 🔒 in your browser's address bar
3. Click it and you should see "Connection is secure"

---

## Step 7: Monitoring & Logs (5 mins)

### 7.1 View Logs
If something breaks, you need to check logs:

1. In Amplify Console, click your app
2. Click **"Monitoring"** in left sidebar
3. Or go to **"Build history"** and click a build to see detailed logs

### 7.2 Set Up Alerts (Optional)
1. In AWS Console, search for **"CloudWatch"**
2. Click **"CloudWatch"**
3. Click **"Alarms"** → **"Create alarm"**
4. Configure to email you if your site goes down
5. This is advanced - skip for now if it seems complex

---

## Common Issues & Solutions

### Issue: "Build Failed" in Amplify
**What to check:**
1. Click the failed build
2. Scroll through the logs to find the red error text
3. Common causes:
   - Missing environment variable
   - Build error in your code
   - Node.js version mismatch

**Fix:**
- Check all environment variables are set correctly
- Make sure `npm run build` works locally first

### Issue: "Cannot connect to MongoDB"
**Fix:**
1. Check `MONGODB_URI` is correct in Amplify environment variables
2. Make sure MongoDB Atlas allows access from anywhere (or your AWS IP)
3. Check database user password is correct

### Issue: "Authentication not working"
**Fix:**
1. Make sure `NEXTAUTH_URL` matches your actual domain exactly
2. Include `https://` - don't forget the `s`!
3. No trailing slash at the end
4. Redeploy after changing environment variables

### Issue: "Images not loading"
**Fix:**
1. Check `next.config.ts` has `images: { unoptimized: true }`
2. This is already done if you followed this guide
3. Redeploy if you changed the config

### Issue: "AI chat not responding"
**Fix:**
1. Check `GROQ_API_KEY` is set correctly
2. Verify the API key hasn't expired at https://console.groq.com
3. Check browser console for errors (F12 → Console)

---

## Next Steps (After Deployment)

### Enable Automatic Deployments
By default, every time you push to GitHub main branch, Amplify will auto-deploy!

Test it:
1. Make a small change to your code
2. Commit and push to GitHub
3. Watch Amplify automatically start a new build
4. Your site updates automatically in 2-3 minutes

### Add a Staging Environment
Want to test changes before going live?

1. In Amplify, click your app
2. Click **"Hosting"** → **"Branch auto-detection"**
3. Enable and add a pattern like `staging`
4. Now when you push to a `staging` branch, it creates a separate deployment

### Set Up a Team
If working with others:
1. Add them to your GitHub repository
2. They can push code and it will auto-deploy
3. Each person should NOT need their own AWS account

---

## Cost Estimates

### AWS Amplify (what we're using)
| Usage Level | Estimated Monthly Cost |
|-------------|----------------------|
| Very small (just testing) | **$0-5** |
| Small startup | **$5-20** |
| Medium traffic | **$20-50** |

**What's free:**
- First 1,000 build minutes per month
- First 5GB storage
- First 15GB data transfer out

### MongoDB Atlas
- Free tier (M0): **$0** (good for startups)
- Paid tiers start at **$57/month**

### Domain (Route 53)
- **$12-15/year** per domain

---

## Quick Reference Commands

```bash
# Check if build works locally
npm run build

# Push code to trigger deployment
git add .
git commit -m "Update for deployment"
git push origin main

# View Amplify logs from CLI (optional)
npm install -g @aws-amplify/cli
amplify console
```

---

## Help & Support

### If You Get Stuck:
1. **Check AWS Amplify docs:** https://docs.aws.amazon.com/amplify/
2. **Check Next.js deployment docs:** https://nextjs.org/docs/deployment
3. **AWS Free Tier limits:** https://aws.amazon.com/free/
4. **MongoDB Atlas docs:** https://docs.atlas.mongodb.com/

### Emergency Contacts:
- AWS Support (free tier): Create a case in AWS Console
- MongoDB Support: https://support.mongodb.com

---

## Checklist - Before You Start

- [ ] AWS account created
- [ ] Credit card added to AWS (for verification)
- [ ] Code works locally (`npm run dev`)
- [ ] Code pushed to GitHub
- [ ] MongoDB Atlas cluster running
- [ ] Environment variables ready (copy from `.env.local`)

## Checklist - During Deployment

- [ ] Repository connected to Amplify
- [ ] All 5 environment variables added
- [ ] First deployment successful
- [ ] URLs updated and redeployed
- [ ] MongoDB network access configured
- [ ] Login/authentication tested
- [ ] AI chat tested

## Checklist - After Deployment

- [ ] Custom domain added (optional)
- [ ] SSL certificate verified (lock icon)
- [ ] Auto-deployment tested (push to GitHub)
- [ ] Team members can access
- [ ] Cost monitoring set up (optional)
5,1,3,2
---

**🎉 You're done! Your app is now live on AWS.**

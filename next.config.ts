import type { NextConfig } from "next";

const nextConfig: NextConfig = {
  // Enable standalone output for containerized deployment (ECS)
  // This creates a minimal server.js that can run without node_modules
  output: 'standalone',

  // Image optimization configuration
  images: {
    // Disable default optimization for static export compatibility
    // Use 'unoptimized: true' if deploying to S3/CloudFront
    // Set to false if using Next.js Image Optimization API
    unoptimized: true,

    // Remote image domains (if loading external images)
    remotePatterns: [
      {
        protocol: 'https',
        hostname: '*.amazonaws.com',
      },
    ],
  },

  // Experimental features (Next.js 16)
  experimental: {
    // Enable if using server actions
    // serverActions: true,
  },

  // Headers for security
  async headers() {
    return [
      {
        source: '/(.*)',
        headers: [
          {
            key: 'X-Content-Type-Options',
            value: 'nosniff',
          },
          {
            key: 'X-Frame-Options',
            value: 'DENY',
          },
          {
            key: 'X-XSS-Protection',
            value: '1; mode=block',
          },
        ],
      },
    ];
  },

  // Trailing slash configuration
  trailingSlash: false,

  // Compression (handled by CloudFront/ALB in production)
  compress: true,
};

export default nextConfig;

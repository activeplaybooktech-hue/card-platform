import type { NextConfig } from "next";

const config: NextConfig = {
  poweredByHeader: false,
  reactStrictMode: true,
  transpilePackages: ["@active-playbook/design-tokens", "@active-playbook/ui-web"]
};

export default config;

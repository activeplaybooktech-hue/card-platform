"use client";

import { Refine } from "@refinedev/core";
import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { useState, type ReactNode } from "react";

export const Providers = ({ children }: { readonly children: ReactNode }) => {
  const [queryClient] = useState(
    () =>
      new QueryClient({
        defaultOptions: { queries: { retry: false, staleTime: Number.POSITIVE_INFINITY } }
      })
  );

  return (
    <QueryClientProvider client={queryClient}>
      <Refine options={{ syncWithLocation: false, warnWhenUnsavedChanges: false }}>
        {children}
      </Refine>
    </QueryClientProvider>
  );
};

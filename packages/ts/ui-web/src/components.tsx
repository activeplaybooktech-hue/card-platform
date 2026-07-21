import * as DialogPrimitive from "@radix-ui/react-dialog";
import {
  forwardRef,
  type ButtonHTMLAttributes,
  type InputHTMLAttributes,
  type ReactNode,
  type SelectHTMLAttributes
} from "react";

export interface ApButtonProps extends ButtonHTMLAttributes<HTMLButtonElement> {
  readonly loading?: boolean;
  readonly tone?: "primary" | "secondary" | "quiet";
}

export const ApButton = forwardRef<HTMLButtonElement, ApButtonProps>(function ApButton(
  { children, className = "", disabled, loading = false, tone = "primary", ...props },
  ref
) {
  return (
    <button
      {...props}
      ref={ref}
      className={`ap-button ap-button--${tone} ${className}`.trim()}
      disabled={disabled === true || loading}
      aria-busy={loading}
    >
      {loading ? <span className="ap-spinner" aria-hidden="true" /> : null}
      <span>{loading ? "Đang xử lý" : children}</span>
    </button>
  );
});

export interface ApIconButtonProps extends ButtonHTMLAttributes<HTMLButtonElement> {
  readonly label: string;
}

export const ApIconButton = forwardRef<HTMLButtonElement, ApIconButtonProps>(function ApIconButton(
  { children, className = "", label, ...props },
  ref
) {
  return (
    <button
      {...props}
      ref={ref}
      className={`ap-icon-button ${className}`.trim()}
      aria-label={label}
    >
      {children}
    </button>
  );
});

export interface ApTextFieldProps extends InputHTMLAttributes<HTMLInputElement> {
  readonly error?: string;
  readonly hint?: string;
  readonly label: string;
}

export const ApTextField = forwardRef<HTMLInputElement, ApTextFieldProps>(function ApTextField(
  { className = "", error, hint, id, label, ...props },
  ref
) {
  const fieldId = id ?? `ap-field-${label.toLowerCase().replaceAll(/[^a-z0-9]+/gu, "-")}`;
  const helpId = `${fieldId}-help`;
  return (
    <label className="ap-field" htmlFor={fieldId}>
      <span className="ap-field__label">{label}</span>
      <input
        {...props}
        ref={ref}
        id={fieldId}
        className={`ap-input ${className}`.trim()}
        aria-invalid={error === undefined ? undefined : true}
        aria-describedby={hint === undefined && error === undefined ? undefined : helpId}
      />
      {hint !== undefined || error !== undefined ? (
        <span id={helpId} className={error === undefined ? "ap-field__hint" : "ap-field__error"}>
          {error ?? hint}
        </span>
      ) : null}
    </label>
  );
});

export interface ApSelectOption {
  readonly label: string;
  readonly value: string;
}

export interface ApSelectProps extends SelectHTMLAttributes<HTMLSelectElement> {
  readonly label: string;
  readonly options: readonly ApSelectOption[];
}

export const ApSelect = forwardRef<HTMLSelectElement, ApSelectProps>(function ApSelect(
  { id, label, options, ...props },
  ref
) {
  const selectId = id ?? `ap-select-${label.toLowerCase().replaceAll(/[^a-z0-9]+/gu, "-")}`;
  return (
    <label className="ap-field" htmlFor={selectId}>
      <span className="ap-field__label">{label}</span>
      <select {...props} ref={ref} id={selectId} className="ap-input">
        {options.map((option) => (
          <option key={option.value} value={option.value}>
            {option.label}
          </option>
        ))}
      </select>
    </label>
  );
});

export interface ApDialogProps {
  readonly children: ReactNode;
  readonly description: string;
  readonly open: boolean;
  readonly title: string;
  readonly trigger?: ReactNode;
  readonly onOpenChange: (open: boolean) => void;
}

export const ApDialog = ({
  children,
  description,
  onOpenChange,
  open,
  title,
  trigger
}: ApDialogProps) => (
  <DialogPrimitive.Root open={open} onOpenChange={onOpenChange}>
    {trigger === undefined ? null : (
      <DialogPrimitive.Trigger asChild>{trigger}</DialogPrimitive.Trigger>
    )}
    <DialogPrimitive.Portal>
      <DialogPrimitive.Overlay className="ap-dialog__overlay" />
      <DialogPrimitive.Content className="ap-dialog__content">
        <DialogPrimitive.Title className="ap-dialog__title">{title}</DialogPrimitive.Title>
        <DialogPrimitive.Description className="ap-dialog__description">
          {description}
        </DialogPrimitive.Description>
        {children}
      </DialogPrimitive.Content>
    </DialogPrimitive.Portal>
  </DialogPrimitive.Root>
);

export const ApSheet = (props: ApDialogProps) => (
  <div className="ap-sheet">
    <ApDialog {...props} />
  </div>
);

export const ApToast = ({ children }: { readonly children: ReactNode }) => (
  <div className="ap-toast" role="status" aria-live="polite">
    {children}
  </div>
);

export type AsyncStatus = "idle" | "loading" | "success" | "error";

export interface ApAsyncStateProps {
  readonly children?: ReactNode;
  readonly error?: ReactNode;
  readonly loadingLabel?: string;
  readonly status: AsyncStatus;
}

export const ApAsyncState = ({
  children,
  error,
  loadingLabel = "Đang tải",
  status
}: ApAsyncStateProps) => {
  if (status === "loading") {
    return (
      <div className="ap-state" role="status" aria-live="polite">
        {loadingLabel}
      </div>
    );
  }
  if (status === "error") {
    return (
      <div className="ap-state ap-state--error" role="alert">
        {error ?? "Có lỗi xảy ra."}
      </div>
    );
  }
  return status === "success" ? <>{children}</> : null;
};

interface StatePanelProps {
  readonly action?: ReactNode;
  readonly description: string;
  readonly title: string;
}

const StatePanel = ({ action, description, title }: StatePanelProps) => (
  <section className="ap-state-panel" aria-labelledby={`state-${title}`}>
    <h2 id={`state-${title}`}>{title}</h2>
    <p>{description}</p>
    {action}
  </section>
);

export const ApEmptyState = (props: StatePanelProps) => <StatePanel {...props} />;
export const ApErrorState = (props: StatePanelProps) => (
  <div role="alert">
    <StatePanel {...props} />
  </div>
);
export const ApOfflineState = (props: StatePanelProps) => <StatePanel {...props} />;
export const ApPermissionState = (props: StatePanelProps) => <StatePanel {...props} />;

export const ApTrustNotice = ({ children }: { readonly children: ReactNode }) => (
  <aside className="ap-trust-notice">{children}</aside>
);

export const ApStateBadge = ({ children }: { readonly children: ReactNode }) => (
  <span className="ap-state-badge">{children}</span>
);

export interface ApPageShellProps {
  readonly children: ReactNode;
  readonly eyebrow?: string;
  readonly title: string;
}

export const ApPageShell = ({ children, eyebrow, title }: ApPageShellProps) => (
  <main className="ap-page-shell">
    <header className="ap-page-shell__header">
      {eyebrow === undefined ? null : <p className="ap-eyebrow">{eyebrow}</p>}
      <h1>{title}</h1>
    </header>
    {children}
  </main>
);

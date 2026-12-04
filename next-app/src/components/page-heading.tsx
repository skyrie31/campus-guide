import type { ReactNode } from "react";
export function PageHeading({
  eyebrow,
  title,
  children,
  description,
  action,
}: {
  eyebrow: string;
  title: string;
  children?: ReactNode;
  description?: string;
  action?: ReactNode;
}) {
  return (
    <div className="page-heading">
      <div>
        <p className="eyebrow">{eyebrow}</p>
        <h1>{title}</h1>
        {(children || description) && (
          <div className="page-description">{children || description}</div>
        )}
      </div>
      {action && <div className="heading-action">{action}</div>}
    </div>
  );
}

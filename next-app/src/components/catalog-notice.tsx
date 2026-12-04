export function CatalogNotice({
  preview,
  error,
}: {
  preview: boolean;
  error?: string;
}) {
  return (
    <>
      {preview && (
        <p className="notice">
          Preview catalog: showing information preserved from the mobile app.
          Account services will be available after setup.
        </p>
      )}
      {error && (
        <p role="alert" className="notice error">
          {error}
        </p>
      )}
    </>
  );
}

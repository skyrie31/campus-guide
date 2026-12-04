import Link from "next/link";
export default function NotFound() {
  return (
    <>
      <h1>Page not found</h1>
      <p>This campus resource is unavailable.</p>
      <Link href="/">Return home</Link>
    </>
  );
}

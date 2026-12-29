import { useEffect } from "react";
import { applyMeta, type PageMeta } from "../lib/seo";

/** Keep title, description, and canonical URL in step with the page being viewed. */
export function useSeo(meta: PageMeta | null) {
  useEffect(() => {
    if (meta) applyMeta(meta);
    // Compare by value: callers may build a new object on every render.
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [meta?.title, meta?.description, meta?.path, meta?.noindex]);
}

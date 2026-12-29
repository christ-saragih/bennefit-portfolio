import React from "react";
import ReactDOM from "react-dom/client";
import { BrowserRouter } from "react-router-dom";
import { hydrate } from "@tanstack/react-query";
import "./index.css";
import App from "./App";
import { createQueryClient } from "./lib/queryClient";

const rootElement = document.getElementById("root");
if (!rootElement) {
  throw new Error("Could not find root element to mount to");
}

const queryClient = createQueryClient();
const app = (
  <React.StrictMode>
    <BrowserRouter>
      <App queryClient={queryClient} />
    </BrowserRouter>
  </React.StrictMode>
);

// Pages built by scripts/prerender.mjs already contain their HTML and the data it
// was rendered from. Without that (dev server, a project newer than the last
// build) the app renders from scratch.
const state = document.getElementById("app-state")?.textContent;
if (state) {
  hydrate(queryClient, JSON.parse(state));
  ReactDOM.hydrateRoot(rootElement, app);
} else {
  ReactDOM.createRoot(rootElement).render(app);
}

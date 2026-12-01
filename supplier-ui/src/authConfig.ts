import { Configuration } from "@azure/msal-browser";

export const msalConfig: Configuration = {
  auth: {
    clientId: "<YOUR_SPA_CLIENT_ID>",
    authority: "https://login.microsoftonline.com/<YOUR_TENANT_ID>",
    redirectUri: "http://localhost:3000",
  },
};

export const apiRequest = {
  scopes: ["api://<YOUR_API_CLIENT_ID>/Supplier.ReadWrite"],
};

export const DAB_GRAPHQL_ENDPOINT =
  "https://<YOUR_DAB_CONTAINER_APP_FQDN>/graphql";

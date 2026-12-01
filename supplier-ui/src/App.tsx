import React, { useState } from "react";
import { useMsal } from "@azure/msal-react";
import { apiRequest, DAB_GRAPHQL_ENDPOINT } from "./authConfig";

export function App() {
  const { instance, accounts } = useMsal();
  const [output, setOutput] = useState<string>("");

  const getToken = async () => {
    const response = await instance.acquireTokenSilent({
      ...apiRequest,
      account: accounts[0],
    });
    return response.accessToken;
  };

  const submitCellMetrics = async () => {
    const token = await getToken();
    const query = `
      mutation SubmitCell($item: CreateCellSubmissionInput!) {
        createCellSubmission(item: $item) {
          SubmissionID
          PackSerial
        }
      }
    `;
    const variables = {
      item: {
        SupplierEmail: accounts[0]?.username,
        PackSerial: "PACK-DEMO-PASS",
        CathodeChemistry: "LFP",
        TotalMassKg: 500.0,
        ActiveMaterialMassKg: 370.0,
        CarbonFootprintKg: 41.5,
      },
    };

    const res = await fetch(DAB_GRAPHQL_ENDPOINT, {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        Authorization: `Bearer ${token}`,
      },
      body: JSON.stringify({ query, variables }),
    });
    setOutput(JSON.stringify(await res.json(), null, 2));
  };

  const fetchPackReadiness = async () => {
    const token = await getToken();
    const query = `
      query GetPackStatus {
        packReadinesses {
          items {
            PackSerial
            CathodeChemistry
            MassBalanceRatio
            CarbonFootprintKg
            PackReadinessStatus
          }
        }
      }
    `;
    const res = await fetch(DAB_GRAPHQL_ENDPOINT, {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        Authorization: `Bearer ${token}`,
      },
      body: JSON.stringify({ query }),
    });
    setOutput(JSON.stringify(await res.json(), null, 2));
  };

  return (
    <div style={{ padding: 24, fontFamily: "sans-serif" }}>
      <h2>Rayfin EU Battery Passport — Supplier Portal</h2>
      <button onClick={() => instance.loginPopup(apiRequest)}>Sign In (Entra ID)</button>{" "}
      <button onClick={submitCellMetrics}>Submit Cell Metrics</button>{" "}
      <button onClick={fetchPackReadiness}>Check Gold Readiness</button>
      <pre style={{ background: "#111", color: "#0f0", padding: 16, marginTop: 16 }}>
        {output}
      </pre>
    </div>
  );
}

export default App;

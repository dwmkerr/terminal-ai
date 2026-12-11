import { ExecutionContext } from "../../execution-context/execution-context";
import { printConfig } from "../../print/print-config";

export async function config(executionContext: ExecutionContext) {
  console.log(`# Sources`);
  console.log(`config: ${executionContext.configFilePath}`);
  const envVars = ["AI_API_KEY", "AI_BASE_URL", "AI_MODEL", "AI_PROVIDER"];
  const setVars = envVars.filter((v) => process.env[v]);
  if (setVars.length > 0) {
    console.log(`env: ${setVars.join(", ")}`);
  }
  console.log(`---\n# Config`);
  console.log(
    printConfig(executionContext.config, executionContext.isTTYstdout, 0),
  );
  console.log(`---\n# Execution Context Provider`);
  console.log(
    printConfig(executionContext.provider, executionContext.isTTYstdout, 0),
  );
}

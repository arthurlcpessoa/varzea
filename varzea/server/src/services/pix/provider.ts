import crypto from "node:crypto";
import { config } from "../../config.js";
import { buildBrCode } from "./brcode.js";

export interface PixChargeInput {
  amountCents: number;
  pixKey: string;
  receiverName: string;
  receiverCity: string;
  description: string;
}

export interface PixCharge {
  txid: string;
  copyPaste: string;
}

export interface PixProvider {
  readonly name: string;
  createCharge(input: PixChargeInput): Promise<PixCharge>;
  checkCharge(txid: string): Promise<"PAID" | "PENDING" | null>;
}

export const manualPixProvider: PixProvider = {
  name: "manual",
  async createCharge(input) {
    const txid = `VZ${crypto.randomBytes(9).toString("hex").toUpperCase()}`.slice(0, 25);
    const copyPaste = buildBrCode({
      pixKey: input.pixKey,
      merchantName: input.receiverName,
      merchantCity: input.receiverCity,
      amountCents: input.amountCents,
      txid,
      description: input.description,
    });
    return { txid, copyPaste };
  },
  async checkCharge() {
    return null;
  },
};

export function getPixProvider(): PixProvider {
  switch (config.pixProvider) {
    case "manual":
    default:
      return manualPixProvider;
  }
}

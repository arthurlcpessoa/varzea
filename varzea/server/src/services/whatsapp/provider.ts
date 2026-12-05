import { config } from "../../config.js";

export interface WhatsAppProvider {
  readonly name: string;
  sendMessage(to: string, text: string): Promise<void>;
}

export const consoleWhatsAppProvider: WhatsAppProvider = {
  name: "console",
  async sendMessage(to, text) {
    if (process.env.NODE_ENV !== "test") {
      console.log(`[whatsapp → ${to}] ${text.replace(/\n/g, " ⏎ ")}`);
    }
  },
};

export function getWhatsAppProvider(): WhatsAppProvider {
  switch (config.whatsappProvider) {
    case "console":
    default:
      return consoleWhatsAppProvider;
  }
}

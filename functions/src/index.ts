import {onRequest} from "firebase-functions/v2/https";
import {defineSecret} from "firebase-functions/params";
import {GoogleGenerativeAI} from "@google/generative-ai";
import * as logger from "firebase-functions/logger";

// Define the secret for Gemini API key
const apiKeySecret = defineSecret("GEMINI_API_KEY");

// Define types for request data
interface ChatMessage {
  role: "user" | "model";
  text: string;
}

interface ChatRequest {
  prompt: string;
  history?: ChatMessage[];
  systemPrompt?: string;
}

// Export the HTTP request handler
export const chat = onRequest(
  {
    secrets: [apiKeySecret],
    cors: true, // Allow CORS for all origins
    maxInstances: 10, // Limit concurrent executions for cost control
    memory: "512MiB", // Memory allocation
    timeoutSeconds: 120, // Max execution time (2 minutes)
  },
  async (req, res) => {
    try {
      // Only allow POST requests
      if (req.method !== "POST") {
        res.status(405).json({
          success: false,
          error: "Method not allowed. Use POST.",
        });
        return;
      }

      // Extract data from request body
      const requestData = req.body.data || req.body;
      const {prompt, history, systemPrompt} = requestData as ChatRequest;

      logger.info("Chat request received", {
        promptLength: prompt?.length || 0,
        historyLength: history?.length || 0,
        hasSystemPrompt: !!systemPrompt,
      });

      // Validate input
      if (!prompt || typeof prompt !== "string") {
        res.status(400).json({
          success: false,
          error: "Invalid prompt: must be a non-empty string",
        });
        return;
      }

      // Get API key from secret
      const apiKey = apiKeySecret.value();
      if (!apiKey) {
        res.status(500).json({
          success: false,
          error: "API key not configured",
        });
        return;
      }

      // Initialize Gemini AI
      const genAI = new GoogleGenerativeAI(apiKey);

      // Get the model
      const model = genAI.getGenerativeModel({
        model: "gemini-2.0-flash-exp",
        systemInstruction: systemPrompt || undefined,
      });

      // Convert history to Gemini format
      const chatHistory = history?.map((msg) => ({
        role: msg.role,
        parts: [{text: msg.text}],
      })) || [];

      // Start chat with history
      const chat = model.startChat({
        history: chatHistory,
      });

      // Send message and get response
      const result = await chat.sendMessage(prompt);
      const response = result.response;
      const responseText = response.text();

      logger.info("Chat response generated", {
        responseLength: responseText.length,
      });

      // Return successful response
      res.status(200).json({
        success: true,
        response: responseText,
      });
    } catch (error) {
      logger.error("Error in chat function", {error});

      // Return error response
      const errorMessage = error instanceof Error ?
        error.message :
        "Unknown error occurred";

      res.status(500).json({
        success: false,
        error: errorMessage,
      });
    }
  }
);

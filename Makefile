# Firebase project ID
PROJECT = chat-llm-lightbridge

# Build Flutter web app
build:
	flutter build web --release

# Deploy everything (functions + hosting)
deploy: build
	firebase deploy --project $(PROJECT)

# Deploy only Cloud Functions
deploy-functions:
	cd functions && npm run build && cd ..
	firebase deploy --only functions --project $(PROJECT)

# Deploy only Hosting
deploy-hosting: build
	firebase deploy --only hosting --project $(PROJECT)

# Clean build artifacts
clean:
	flutter clean
	rm -rf functions/lib

# View function logs
logs:
	firebase functions:log --project $(PROJECT)

# Help
help:
	@echo "Available commands:"
	@echo "  make build           - Build Flutter web app"
	@echo "  make deploy          - Build and deploy everything"
	@echo "  make deploy-functions - Deploy Cloud Functions only"
	@echo "  make deploy-hosting  - Build and deploy Hosting only"
	@echo "  make clean           - Clean build artifacts"
	@echo "  make logs            - View Cloud Function logs"

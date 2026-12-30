FROM node:24-bookworm-slim AS build
RUN apt-get update && apt-get install -y --no-install-recommends unzip && rm -rf /var/lib/apt/lists/*
WORKDIR /source
COPY AutoDiag_v3.3_Mobile.zip /tmp/source.zip
RUN unzip -q /tmp/source.zip -d /source
WORKDIR /source/AutoDiag-final/backend
RUN npm ci && npm run build && npm prune --omit=dev

FROM node:24-bookworm-slim
WORKDIR /app
COPY --from=build /source/AutoDiag-final/backend/node_modules ./node_modules
COPY --from=build /source/AutoDiag-final/backend/dist ./dist
COPY --from=build /source/AutoDiag-final/backend/public ./public
COPY --from=build /source/AutoDiag-final/backend/package.json ./
USER node
ENV NODE_ENV=production HOST=0.0.0.0 PORT=3000 AI_MODE=multi DEMO_MODE=false LOCAL_TEST_MODE=false FREE_CLOUD_ENABLED=false PAYMOB_ENABLED=false MANUAL_PAYMENT_ENABLED=true
EXPOSE 3000
CMD ["node","dist/main.js"]

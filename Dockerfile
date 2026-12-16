# Imagen endurecida:
# - dependencias exactas del lockfile (npm ci)
# - los archivos de la app son de root (solo lectura para la app)
# - el proceso corre como el usuario sin privilegios "node"
FROM node:25-alpine AS builder
WORKDIR /app
ENV NEXT_TELEMETRY_DISABLED=1
ARG NEXT_PUBLIC_API_URL
ENV NEXT_PUBLIC_API_URL=$NEXT_PUBLIC_API_URL
COPY package.json package-lock.json ./
RUN npm ci --no-audit --no-fund
COPY . .
# Sin "npm prune --omit=dev": Next 15 necesita typescript en runtime para
# leer next.config.ts. Al subir a Next 16 se puede agregar.
RUN npm run build

FROM node:25-alpine
WORKDIR /app
ENV NODE_ENV=production
ENV NEXT_TELEMETRY_DISABLED=1
COPY --from=builder /app ./
# Lo único que Next necesita escribir en runtime es su caché
RUN mkdir -p .next/cache && chown -R node:node .next/cache
USER node
EXPOSE 3000
CMD ["node_modules/.bin/next", "start"]

FROM node@sha256:f0960f8dc047f358e3fb428f36ccba21732194fa5f0cac849f401e63e62fb9e6 AS build

WORKDIR /app

COPY package.json package-lock.json .npmrc ./

RUN npm ci --ignore-scripts --omit=dev

COPY src ./src

FROM gcr.io/distroless/nodejs22-debian13@sha256:c73ddeb03e1dc2d579aa111c83d6699c6b8b487e35c0c631d4a3a20229fc25ee

WORKDIR /app

COPY --from=build --chown=10001:10001 /app/node_modules ./node_modules
COPY --from=build --chown=10001:10001 /app/src ./src

ENV NODE_ENV=production

USER 10001:10001

EXPOSE 3000

CMD ["src/index.js"]

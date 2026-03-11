# ---- Build Stage ----
FROM node:18-alpine AS builder

# Set the working directory
WORKDIR /app

# Copy package files and install dependencies (including 'devDependencies' for building)
COPY package*.json ./
RUN npm install

# Copy the rest of the application source code
COPY . .

# Build the TypeScript code
RUN npm run build

# ---- Production Stage ----
FROM node:18-alpine

# Set the working directory
WORKDIR /app

# Copy only the necessary artifacts from the 'builder' stage
COPY --from=builder /app/package*.json ./
COPY --from=builder /app/node_modules ./node_modules
COPY --from=builder /app/dist ./dist

# Expose the port your app runs on
EXPOSE 3000

# Define the command to run your app
CMD ["node", "test"]

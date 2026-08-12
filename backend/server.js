const app = require('./src/app');
const connectDB = require('./src/config/database');
const { port } = require('./src/config/env');

const startServer = async () => {
  await connectDB();
  app.listen(port, () => {
    console.log(`🚀 Server running in ${process.env.NODE_ENV || 'development'} mode on port ${port}`);
  });
};

startServer();
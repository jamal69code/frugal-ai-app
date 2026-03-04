// const express = require('express');
// const cors = require('cors');
// const { db } = require('./config/firebase');
// const app = express();

// app.use(cors()); // Fixes the Chrome port rejection
// app.use(express.json());

// // API to save investment to Firestore
// app.post('/api/invest', async (req, res) => {
//     const { userId, asset, amount } = req.body;
//     try {
//         await db.collection('investments').add({
//             userId, asset, amount, timestamp: new Date()
//         });
//         res.status(200).send({ message: "Investment Saved" });
//     } catch (e) {
//         res.status(500).send({ error: e.message });
//     }
// });

// app.listen(8080, () => console.log("🚀 Server running on 8080"));


const express = require('express');
const cors = require('cors'); // Vital for Chrome
const investRoutes = require('./routes/investRoutes');

const app = express();

// 1. Enable CORS so Flutter on any port can connect
app.use(cors()); 
app.use(express.json());

// 2. Link your investment routes
// app.use('/api', investRoutes);

// 3. Default route to check if server is alive
app.get('/', (req, res) => {
    res.send("🚀 Frugal AI Backend is running on Port 8080");
});

const PORT = 8080;
app.listen(PORT, () => {
    console.log(`✅ Server listening at http://localhost:${PORT}`);
});
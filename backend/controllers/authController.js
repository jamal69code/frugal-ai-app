// Change this line from '../config/db' to '../config/firebase'
const { auth, db } = require('../config/firebase');

exports.registerUser = async (req, res) => {
    const { name, email, password } = req.body;
    try {
        const userRecord = await auth.createUser({
            email,
            password,
            displayName: name,
        });

        // Save to Firestore
        await db.collection('users').doc(userRecord.uid).set({
            name,
            email,
            createdAt: new Date().toISOString(),
        });

        res.status(201).json({ success: true, message: "User created" });
    } catch (error) {
        res.status(400).json({ success: false, error: error.message });
    }
};

exports.loginUser = async (req, res) => {
    const { idToken } = req.body;
    try {
        const decodedToken = await auth.verifyIdToken(idToken);
        res.status(200).json({ success: true, uid: decodedToken.uid });
    } catch (error) {
        res.status(401).json({ success: false, error: "Unauthorized" });
    }
};
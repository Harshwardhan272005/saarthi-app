const db = require("../config/db").promise();
const bcrypt = require("bcrypt");
const crypto = require("crypto");
const jwt = require("jsonwebtoken");
const transporter = require("../config/email");

const normalizeEmail = (email) =>
    typeof email === "string"
        ? email.trim().toLowerCase()
        : "";

const isValidEmail = (email) =>
    /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email);


// 1. SEND OTP
const sendOtp = async (req, res) => {
    const email = normalizeEmail(req.body.email);

    if (!isValidEmail(email)) {
        return res.status(400).json({
            success: false,
            message: "Valid email is required"
        });
    }

    try {
        const [users] = await db.query(
            "SELECT id FROM users WHERE email = ?",
            [email]
        );

        if (users.length > 0) {
            return res.status(400).json({
                success: false,
                message: "Email already registered"
            });
        }

        const [existing] = await db.query(
            `SELECT id FROM email_verifications
             WHERE email = ?
             AND created_at > NOW() - INTERVAL 60 SECOND`,
            [email]
        );

        if (existing.length > 0) {
            return res.status(429).json({
                success: false,
                message: "Please wait before requesting another OTP"
            });
        }

        const otp = crypto
            .randomInt(100000, 1000000)
            .toString();

        const otpHash = await bcrypt.hash(otp, 10);

        const expiresAt = new Date(
            Date.now() + 5 * 60 * 1000
        );

        await db.query(
            `INSERT INTO email_verifications
                (email, otp_hash, expires_at, attempts, verified_at)
             VALUES (?, ?, ?, 0, NULL)
             ON DUPLICATE KEY UPDATE
                otp_hash = ?,
                expires_at = ?,
                attempts = 0,
                verified_at = NULL,
                created_at = CURRENT_TIMESTAMP`,
            [email, otpHash, expiresAt, otpHash, expiresAt]
        );

        await transporter.sendMail({
            from: process.env.EMAIL_USER,
            to: email,
            subject: "Saarthi Email Verification",
            text: `Your Saarthi verification OTP is ${otp}. It expires in 5 minutes.`
        });

        return res.status(200).json({
            success: true,
            message: "OTP sent successfully"
        });

    } catch (error) {
        console.error("Send OTP error:", error.message);

        return res.status(500).json({
            success: false,
            message: "Failed to send OTP"
        });
    }
};


// 2. VERIFY OTP
const verifyOtp = async (req, res) => {
    const email = normalizeEmail(req.body.email);
    const otp = String(req.body.otp || "");

    if (!isValidEmail(email) || !/^\d{6}$/.test(otp)) {
        return res.status(400).json({
            success: false,
            message: "Valid email and 6-digit OTP are required"
        });
    }

    if (!process.env.JWT_VERIFICATION_SECRET) {
        return res.status(500).json({
            success: false,
            message: "Verification configuration error"
        });
    }

    let connection;

    try {
        connection = await db.getConnection();
        await connection.beginTransaction();

        const [records] = await connection.query(
            `SELECT *, expires_at > NOW() AS is_valid
             FROM email_verifications
             WHERE email = ?
             FOR UPDATE`,
            [email]
        );

        if (records.length === 0) {
            await connection.rollback();

            return res.status(400).json({
                success: false,
                message: "Request an OTP first"
            });
        }

        const record = records[0];

        if (record.verified_at) {
            await connection.rollback();

            return res.status(400).json({
                success: false,
                message: "Email already verified. Please register."
            });
        }

        if (!record.is_valid) {
            await connection.rollback();

            return res.status(400).json({
                success: false,
                message: "OTP expired. Request a new OTP."
            });
        }

        if (record.attempts >= 5) {
            await connection.rollback();

            return res.status(429).json({
                success: false,
                message: "Too many attempts. Request a new OTP."
            });
        }

        const isValid = await bcrypt.compare(
            otp,
            record.otp_hash
        );

        if (!isValid) {
            await connection.query(
                `UPDATE email_verifications
                 SET attempts = attempts + 1
                 WHERE email = ?`,
                [email]
            );

            await connection.commit();

            return res.status(400).json({
                success: false,
                message: "Incorrect OTP"
            });
        }

        await connection.query(
            `UPDATE email_verifications
             SET verified_at = NOW()
             WHERE email = ?`,
            [email]
        );

        const verificationToken = jwt.sign(
            {
                email,
                purpose: "email_verification"
            },
            process.env.JWT_VERIFICATION_SECRET,
            { expiresIn: "15m" }
        );

        await connection.commit();

        return res.status(200).json({
            success: true,
            message: "Email verified successfully",
            verificationToken
        });

    } catch (error) {
        if (connection) {
            await connection.rollback();
        }

        console.error("Verify OTP error:", error.message);

        return res.status(500).json({
            success: false,
            message: "OTP verification failed"
        });

    } finally {
        if (connection) connection.release();
    }
};


// 3. REGISTER ACCOUNT
const register = async (req, res) => {
    const { fullName, phone, password, verificationToken } =
        req.body;

    const email = normalizeEmail(req.body.email);

    if (
        typeof fullName !== "string" ||
        !fullName.trim() ||
        fullName.trim().length > 100 ||
        !isValidEmail(email) ||
        typeof phone !== "string" ||
        !/^\d{10}$/.test(phone) ||
        typeof password !== "string" ||
        password.length < 8 ||
        Buffer.byteLength(password, "utf8") > 72 ||
        !verificationToken
    ) {
        return res.status(400).json({
            success: false,
            message: "Valid name, phone, email, password and verification token are required"
        });
    }

    let decoded;

    try {
        decoded = jwt.verify(
            verificationToken,
            process.env.JWT_VERIFICATION_SECRET
        );
    } catch (error) {
        return res.status(401).json({
            success: false,
            message: "Verification expired or invalid. Verify email again."
        });
    }

    if (
        decoded.purpose !== "email_verification" ||
        decoded.email !== email
    ) {
        return res.status(403).json({
            success: false,
            message: "Email verification does not match"
        });
    }

    let connection;

    try {
        const passwordHash = await bcrypt.hash(password, 10);

        connection = await db.getConnection();
        await connection.beginTransaction();

        const [records] = await connection.query(
            `SELECT id FROM email_verifications
             WHERE email = ? AND verified_at IS NOT NULL
             FOR UPDATE`,
            [email]
        );

        if (records.length === 0) {
            await connection.rollback();

            return res.status(403).json({
                success: false,
                message: "Email verification is required"
            });
        }

        const [existing] = await connection.query(
            "SELECT id FROM users WHERE email = ?",
            [email]
        );

        if (existing.length > 0) {
            await connection.rollback();

            return res.status(400).json({
                success: false,
                message: "Email already registered"
            });
        }

        await connection.query(
            `INSERT INTO users
                (full_name, phone, email, password_hash)
             VALUES (?, ?, ?, ?)`,
            [
                fullName.trim(),
                phone,
                email,
                passwordHash
            ]
        );

        await connection.query(
            "DELETE FROM email_verifications WHERE email = ?",
            [email]
        );

        await connection.commit();

        return res.status(201).json({
            success: true,
            message: "Registration successful"
        });

    } catch (error) {
        if (connection) {
            await connection.rollback();
        }

        if (error.code === "ER_DUP_ENTRY") {
            return res.status(400).json({
                success: false,
                message: "Email already registered"
            });
        }

        console.error("Registration error:", error.message);

        return res.status(500).json({
            success: false,
            message: "Account creation failed"
        });

    } finally {
        if (connection) connection.release();
    }
};


// 4. LOGIN
const login = async (req, res) => {
    const email = normalizeEmail(req.body.email);
    const { password } = req.body;

    if (
        !isValidEmail(email) ||
        typeof password !== "string" ||
        !password
    ) {
        return res.status(400).json({
            success: false,
            message: "Email and password are required"
        });
    }

    try {
        const [users] = await db.query(
         `SELECT id, full_name, phone, email, password_hash
          FROM users
         WHERE email = ?`,
        [email]
        );
        

        if (users.length === 0) {
            return res.status(401).json({
                success: false,
                message: "Invalid email or password"
            });
        }

        const user = users[0];

        const isMatch = await bcrypt.compare(
            password,
            user.password_hash
        );

        if (!isMatch) {
            return res.status(401).json({
                success: false,
                message: "Invalid email or password"
            });
        }

        const token = jwt.sign(
            {
                userId: user.id,
                email: user.email
            },
            process.env.JWT_SECRET,
            {
                expiresIn: process.env.JWT_EXPIRES_IN || "1d"
            }
        );

        return res.status(200).json({
            success: true,
            message: "Login successful",
            token,
            user: {
                id: user.id,
                fullName: user.full_name,
                email: user.email,
                phone: user.phone
            }
        });

    } catch (error) {
        console.error("Login error:", error.message);

        return res.status(500).json({
            success: false,
            message: "Login failed"
        });
    }
};


module.exports = {
    sendOtp,
    verifyOtp,
    register,
    login
};
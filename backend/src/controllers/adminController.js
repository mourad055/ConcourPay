const pool = require('../config/db');
const bcrypt = require('bcryptjs');

// ─── GET tous les admins ─────────────────────────────────────────
exports.getTousLesAdmins = async(req, res) => {
    try {
        const { recherche, role, est_actif, page = 1, limite = 10 } = req.query;
        const offset = (page - 1) * limite;

        let conditions = ['1=1'];
        let valeurs = [];

        if (recherche) {
            conditions.push('(nom LIKE ? OR prenom LIKE ? OR email LIKE ?)');
            const q = `%${recherche}%`;
            valeurs.push(q, q, q);
        }
        if (role && role !== 'Tous') {
            conditions.push('role = ?');
            valeurs.push(role);
        }
        if (est_actif !== undefined) {
            conditions.push('est_actif = ?');
            valeurs.push(est_actif === 'true' ? 1 : 0);
        }

        const where = conditions.join(' AND ');

        const [
            [{ total }]
        ] = await pool.query(
            `SELECT COUNT(*) AS total FROM administrateurs WHERE ${where}`,
            valeurs
        );

        const [admins] = await pool.query(
            `SELECT id, nom, prenom, email, role, telephone, est_actif, created_at
       FROM administrateurs WHERE ${where}
       ORDER BY created_at DESC
       LIMIT ? OFFSET ?`, [...valeurs, Number(limite), Number(offset)]
        );

        res.status(200).json({
            success: true,
            total,
            page: Number(page),
            pages: Math.ceil(total / limite),
            data: admins,
        });

    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
};

// ─── GET un admin par ID ─────────────────────────────────────────
exports.getAdminParId = async(req, res) => {
    try {
        const [rows] = await pool.query(
            `SELECT id, nom, prenom, email, role, telephone, est_actif, created_at
       FROM administrateurs WHERE id = ?`, [req.params.id]
        );
        if (rows.length === 0) {
            return res.status(404).json({ success: false, message: 'Admin introuvable' });
        }
        res.status(200).json({ success: true, data: rows[0] });
    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
};

// ─── (POST) créer un admin ─────────────────────────────────────────
exports.creerAdmin = async(req, res) => {
    try {
        const { nom, prenom, email, mot_de_passe, role = 'admin', telephone } = req.body;

        if (!nom || !prenom || !email || !mot_de_passe) {
            return res.status(400).json({ success: false, message: 'Champs obligatoires manquants' });
        }

        const [existant] = await pool.query(
            'SELECT id FROM administrateurs WHERE email = ?', [email]
        );
        if (existant.length > 0) {
            return res.status(400).json({ success: false, message: 'Email déjà utilisé' });
        }

        const hash = await bcrypt.hash(mot_de_passe, 12);

        const [result] = await pool.query(
            `INSERT INTO administrateurs (nom, prenom, email, mot_de_passe, role, telephone)
       VALUES (?, ?, ?, ?, ?, ?)`, [nom, prenom, email, hash, role, telephone || null]
        );

        const [nouvelAdmin] = await pool.query(
            `SELECT id, nom, prenom, email, role, telephone, est_actif, created_at
       FROM administrateurs WHERE id = ?`, [result.insertId]
        );

        res.status(201).json({ success: true, data: nouvelAdmin[0] });

    } catch (err) {
        res.status(400).json({ success: false, message: err.message });
    }
};

// ─── (PUT) modifier un admin ───────────────────────────────────────
exports.modifierAdmin = async(req, res) => {
    try {
        const { nom, prenom, email, role, telephone, est_actif } = req.body;
        const id = req.params.id;

        const [existant] = await pool.query(
            'SELECT id FROM administrateurs WHERE id = ?', [id]
        );
        if (existant.length === 0) {
            return res.status(404).json({ success: false, message: 'Admin introuvable' });
        }

        if (email) {
            const [doublon] = await pool.query(
                'SELECT id FROM administrateurs WHERE email = ? AND id != ?', [email, id]
            );
            if (doublon.length > 0) {
                return res.status(400).json({ success: false, message: 'Email déjà utilisé' });
            }
        }

        await pool.query(
            `UPDATE administrateurs
       SET nom       = COALESCE(?, nom),
           prenom    = COALESCE(?, prenom),
           email     = COALESCE(?, email),
           role      = COALESCE(?, role),
           telephone = COALESCE(?, telephone),
           est_actif = COALESCE(?, est_actif)
       WHERE id = ?`, [nom, prenom, email, role, telephone, est_actif, id]
        );

        const [adminMaj] = await pool.query(
            `SELECT id, nom, prenom, email, role, telephone, est_actif, updated_at
       FROM administrateurs WHERE id = ?`, [id]
        );

        res.status(200).json({ success: true, data: adminMaj[0] });

    } catch (err) {
        res.status(400).json({ success: false, message: err.message });
    }
};

// ─── (PATCH toggle) actif/inactif ──────────────────────────────────
exports.toggleStatut = async(req, res) => {
    try {
        const id = req.params.id;
        const [rows] = await pool.query(
            'SELECT est_actif FROM administrateurs WHERE id = ?', [id]
        );
        if (rows.length === 0) {
            return res.status(404).json({ success: false, message: 'Admin introuvable' });
        }

        const nouveauStatut = rows[0].est_actif ? 0 : 1;
        await pool.query(
            'UPDATE administrateurs SET est_actif = ? WHERE id = ?', [nouveauStatut, id]
        );

        const [adminMaj] = await pool.query(
            `SELECT id, nom, prenom, email, role, telephone, est_actif
       FROM administrateurs WHERE id = ?`, [id]
        );

        res.status(200).json({ success: true, data: adminMaj[0] });
    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
};

// ─── (DELETE) supprimer un admin ───────────────────────────────────
exports.supprimerAdmin = async(req, res) => {
    try {
        const [result] = await pool.query(
            'DELETE FROM administrateurs WHERE id = ?', [req.params.id]
        );
        if (result.affectedRows === 0) {
            return res.status(404).json({ success: false, message: 'Admin introuvable' });
        }
        res.status(200).json({ success: true, message: 'Admin supprimé avec succès' });
    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
};
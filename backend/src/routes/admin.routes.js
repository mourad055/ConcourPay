const express = require('express');
const router = express.Router();
const {
    getTousLesAdmins,
    getAdminParId,
    creerAdmin,
    modifierAdmin,
    toggleStatut,
    supprimerAdmin,
} = require('../controllers/adminController');

router.route('/')
    .get(getTousLesAdmins)
    .post(creerAdmin);

router.route('/:id')
    .get(getAdminParId)
    .put(modifierAdmin)
    .delete(supprimerAdmin);

router.patch('/:id/statut', toggleStatut);

module.exports = router;
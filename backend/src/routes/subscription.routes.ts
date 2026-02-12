import express from 'express';
import * as subController from '../controllers/subscription.controller';
import { protect } from '../middlewares/auth.middleware';

const router = express.Router();

router.use(protect);

router.get('/me', subController.getMe);
router.post('/upgrade', subController.upgrade);
router.post('/cancel', subController.cancel);

export default router;

import express from 'express';
import * as videoController from '../controllers/video.controller';
import { protect } from '../middlewares/auth.middleware';
import { validate } from '../middlewares/validate.middleware';
import { createVideoSchema } from '../validations/schemas';

const router = express.Router();

router.use(protect);

router.post('/', validate(createVideoSchema), videoController.analyzeVideo);
router.get('/history', videoController.getHistory);
router.get('/:id/status', videoController.getStatus);

export default router;

import express from 'express';
import * as userController from '../controllers/user.controller';
import { protect } from '../middlewares/auth.middleware';
import { validate } from '../middlewares/validate.middleware';
import { updateProfileSchema } from '../validations/schemas';
import { upload } from '../middleware/upload.middleware';

const router = express.Router();

// All routes are protected
router.use(protect);

router.get('/me', userController.getMe);
router.patch('/me', validate(updateProfileSchema), userController.updateMe);
router.delete('/me', userController.deleteMe);
router.post('/upload-avatar', upload.single('avatar'), userController.uploadAvatar);
router.patch('/subscription', userController.updateSubscription);

export default router;

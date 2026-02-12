import express from 'express';
import * as listController from '../controllers/shoppingList.controller';
import { protect } from '../middlewares/auth.middleware';
import { validate } from '../middlewares/validate.middleware';
import { createShoppingListSchema } from '../validations/schemas';

const router = express.Router();

router.use(protect);

router.post('/', validate(createShoppingListSchema), listController.create);
router.get('/:id', listController.get);

export default router;

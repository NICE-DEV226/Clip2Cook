import express from 'express';
import * as recipeController from '../controllers/recipe.controller';
import { searchRecipes, getRecipeById } from "../services/spoonacular.service";
import { protect } from '../middlewares/auth.middleware';

const router = express.Router();

router.use(protect);

router.post('/from-video', recipeController.generateFromVideo);
router.get('/', recipeController.getAll);

// Move search route BEFORE /:id to prevent shadowing
router.get("/search", async (req, res) => {
  try {
    const filters = {
      query: req.query.q as string || '',
      cuisine: req.query.cuisine as string,
      diet: req.query.diet as string,
      type: req.query.type as string,
      includeIngredients: req.query.includeIngredients as string,
    };

    const data = await searchRecipes(filters);
    res.json(data);
    console.log("Route search appelée");
  console.log("Query:", req.query.q);
  } catch (err) {
    console.error("Spoonacular search error:", err);
    res.status(500).json({ error: "Failed to fetch recipes" });
  }
});

// Specific route for Spoonacular recipe details to separate from local DB IDs
router.get("/spoonacular/:id", async (req, res) => {
  try {
    const data = await getRecipeById(Number(req.params.id));
    res.json(data);
  } catch (err) {
    console.error("Spoonacular details error:", err);
    res.status(500).json({ error: "Failed to fetch recipe" });
  }
});

router.get('/:id', recipeController.getOne);
router.post('/:id/favorite', recipeController.toggleFav);
router.delete('/:id/favorite', recipeController.toggleFav);

export default router;

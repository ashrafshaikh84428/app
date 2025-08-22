import 'package:flutter/material.dart';

void main() => runApp(const RecipeApp());

class RecipeApp extends StatelessWidget {
  const RecipeApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Recipe App with Favorites & Profile',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.orange),
        useMaterial3: true,
      ),
      debugShowCheckedModeBanner: false,
      home: const HomeScreen(),
    );
  }
}

class Recipe {
  final String name;
  final String image;
  final double rating;
  final String time;
  final List<String> ingredients;
  final List<String> steps;
  bool isFavorite;

  Recipe({
    required this.name,
    required this.image,
    required this.rating,
    required this.time,
    required this.ingredients,
    required this.steps,
    this.isFavorite = false,
  });
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentTabIndex = 0;

  final List<Recipe> _recipes = [
    Recipe(
      name: 'Spaghetti Carbonara',
      image:
          'https://images.pexels.com/photos/1279330/pexels-photo-1279330.jpeg',
      rating: 4.8,
      time: '25 mins',
      ingredients: [
        '200g spaghetti',
        '100g pancetta',
        '2 eggs',
        '50g cheese',
        'Salt & pepper'
      ],
      steps: [
        'Boil pasta to al dente.',
        'Fry pancetta until crisp.',
        'Mix eggs and cheese.',
        'Drain pasta, toss with pancetta.',
        'Quickly stir in egg mixture.',
        'Serve hot.'
      ],
    ),
    Recipe(
      name: 'Veggie Pizza',
      image: 'https://images.pexels.com/photos/315755/pexels-photo-315755.jpeg',
      rating: 4.6,
      time: '40 mins',
      ingredients: [
        '1 pizza base',
        'Tomato sauce',
        'Mozzarella',
        'Onion, Pepper, Tomato, Olives',
      ],
      steps: [
        'Spread sauce on pizza base.',
        'Add veggies and cheese.',
        'Bake at 220°C for 15 minutes.',
        'Slice & serve!'
      ],
    ),
    Recipe(
      name: 'Classic Pancakes',
      image: 'https://images.pexels.com/photos/376464/pexels-photo-376464.jpeg',
      rating: 4.9,
      time: '15 mins',
      ingredients: [
        '1 cup flour',
        '1 cup milk',
        '1 egg',
        '2 tbsp sugar',
        'Butter'
      ],
      steps: [
        'Whisk flour, milk, egg, and sugar.',
        'Heat pan, add butter.',
        'Pour batter, flip when bubbles form.',
        'Serve with syrup.'
      ],
    ),
  ];

  final TextEditingController _searchController = TextEditingController();
  String _searchText = '';

  List<Recipe> get _filteredRecipes {
    final filtered = (_currentTabIndex == 0
        ? _recipes
        : _recipes.where((r) => r.isFavorite).toList());
    if (_searchText.isEmpty) return filtered;
    return filtered
        .where((r) => r.name.toLowerCase().contains(_searchText.toLowerCase()))
        .toList();
  }

  void _toggleFavorite(Recipe recipe) {
    setState(() {
      recipe.isFavorite = !recipe.isFavorite;
    });
  }

  void _showRecipeDetail(Recipe recipe) {
    Navigator.push(context,
        MaterialPageRoute(builder: (_) => RecipeDetailPage(recipe: recipe)));
  }

  void _showProfile() {
    Navigator.push(
        context, MaterialPageRoute(builder: (_) => const ProfilePage()));
  }

  void _addRecipe() async {
    final newRecipe = await showDialog<Recipe>(
      context: context,
      builder: (context) => const AddRecipeDialog(),
    );

    if (newRecipe != null) {
      setState(() {
        _recipes.add(newRecipe);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Recipe "${newRecipe.name}" added!')),
      );
    }
  }

  Widget _buildRecipeCard(Recipe recipe) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 5,
      clipBehavior: Clip.hardEdge,
      child: InkWell(
        onTap: () => _showRecipeDetail(recipe),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 16 / 9,
              child: Image.network(
                recipe.image,
                fit: BoxFit.cover,
                width: double.infinity,
                errorBuilder: (context, error, stackTrace) => Container(
                  color: Colors.orange[100],
                  child:
                      const Center(child: Icon(Icons.broken_image, size: 50)),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(recipe.name,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 18)),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(Icons.star,
                                color: Colors.orange, size: 18),
                            const SizedBox(width: 4),
                            Text('${recipe.rating}  •  ${recipe.time}',
                                style: TextStyle(color: Colors.grey[700])),
                          ],
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => _toggleFavorite(recipe),
                    icon: Icon(
                      recipe.isFavorite
                          ? Icons.favorite
                          : Icons.favorite_border,
                      color: recipe.isFavorite ? Colors.red : Colors.grey,
                    ),
                    tooltip: recipe.isFavorite
                        ? 'Remove from favorites'
                        : 'Add to favorites',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    final List<Recipe> displayList = _filteredRecipes;

    if (displayList.isEmpty) {
      return const Center(
          child: Text('No recipes found.', style: TextStyle(fontSize: 18)));
    }

    return ListView.builder(
      padding: const EdgeInsets.only(top: 8, bottom: 68),
      itemCount: displayList.length,
      itemBuilder: (context, index) => _buildRecipeCard(displayList[index]),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipe App'),
        actions: [
          IconButton(
            icon: const Icon(Icons.account_circle),
            tooltip: 'Profile',
            onPressed: _showProfile,
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search recipes...',
                prefixIcon: const Icon(Icons.search),
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (value) => setState(() => _searchText = value),
            ),
          ),
        ),
      ),
      body: _buildBody(),
      floatingActionButton: FloatingActionButton(
        onPressed: _addRecipe,
        tooltip: 'Add new recipe',
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentTabIndex,
        selectedItemColor: Colors.orange,
        onTap: (index) {
          setState(() {
            _currentTabIndex = index;
            _searchController.clear();
            _searchText = '';
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.list),
            label: 'All Recipes',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite),
            label: 'Favorites',
          ),
        ],
      ),
    );
  }
}

class AddRecipeDialog extends StatefulWidget {
  const AddRecipeDialog({Key? key}) : super(key: key);

  @override
  State<AddRecipeDialog> createState() => _AddRecipeDialogState();
}

class _AddRecipeDialogState extends State<AddRecipeDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _imageController = TextEditingController();
  final _ratingController = TextEditingController();
  final _timeController = TextEditingController();
  final List<String> _ingredients = [];
  final List<String> _steps = [];

  final _ingredientsController = TextEditingController();
  final _stepsController = TextEditingController();

  void _addIngredient() {
    final text = _ingredientsController.text.trim();
    if (text.isNotEmpty) {
      setState(() {
        _ingredients.add(text);
        _ingredientsController.clear();
      });
    }
  }

  void _addStep() {
    final text = _stepsController.text.trim();
    if (text.isNotEmpty) {
      setState(() {
        _steps.add(text);
        _stepsController.clear();
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _imageController.dispose();
    _ratingController.dispose();
    _timeController.dispose();
    _ingredientsController.dispose();
    _stepsController.dispose();
    super.dispose();
  }

  bool _validateRating(String? value) {
    if (value == null || value.isEmpty) return false;
    final rating = double.tryParse(value);
    return rating != null && rating >= 0 && rating <= 5;
  }

  void _submit() {
    if (!_formKey.currentState!.validate() ||
        _ingredients.isEmpty ||
        _steps.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text(
                'Please fill all fields and add at least one ingredient and step.')),
      );
      return;
    }
    final recipe = Recipe(
      name: _nameController.text.trim(),
      image: _imageController.text.trim().isNotEmpty
          ? _imageController.text.trim()
          : 'https://via.placeholder.com/400?text=No+Image',
      rating: double.parse(_ratingController.text.trim()),
      time: _timeController.text.trim(),
      ingredients: List.from(_ingredients),
      steps: List.from(_steps),
    );
    Navigator.of(context).pop(recipe);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add New Recipe'),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'Recipe Name'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                TextFormField(
                  controller: _imageController,
                  decoration:
                      const InputDecoration(labelText: 'Image URL (optional)'),
                ),
                TextFormField(
                  controller: _ratingController,
                  decoration:
                      const InputDecoration(labelText: 'Rating (0 to 5)'),
                  keyboardType: TextInputType.number,
                  validator: (v) =>
                      _validateRating(v) ? null : 'Enter rating 0-5',
                ),
                TextFormField(
                  controller: _timeController,
                  decoration: const InputDecoration(labelText: 'Total Time'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _ingredientsController,
                  decoration: InputDecoration(
                    labelText: 'Add Ingredient',
                    suffixIcon: IconButton(
                      onPressed: _addIngredient,
                      icon: const Icon(Icons.add),
                      tooltip: 'Add ingredient',
                    ),
                  ),
                ),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: _ingredients
                      .map((ing) => Chip(
                            label: Text(ing),
                            onDeleted: () {
                              setState(() {
                                _ingredients.remove(ing);
                              });
                            },
                          ))
                      .toList(),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _stepsController,
                  decoration: InputDecoration(
                    labelText: 'Add Step',
                    suffixIcon: IconButton(
                      onPressed: _addStep,
                      icon: const Icon(Icons.add),
                      tooltip: 'Add step',
                    ),
                  ),
                ),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: _steps
                      .map((step) => Chip(
                            label: Text(step),
                            onDeleted: () {
                              setState(() {
                                _steps.remove(step);
                              });
                            },
                          ))
                      .toList(),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel')),
        ElevatedButton(onPressed: _submit, child: const Text('Add')),
      ],
    );
  }
}

class RecipeDetailPage extends StatelessWidget {
  final Recipe recipe;
  const RecipeDetailPage({Key? key, required this.recipe}) : super(key: key);

  Widget coloredDot() => Container(
        width: 7,
        height: 7,
        margin: const EdgeInsets.only(right: 8),
        decoration: BoxDecoration(
          color: Colors.orangeAccent,
          shape: BoxShape.circle,
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(recipe.name)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.network(
                recipe.image,
                width: double.infinity,
                height: 210,
                fit: BoxFit.cover,
                errorBuilder: (c, e, s) => Container(
                  height: 210,
                  color: Colors.orange[100],
                  child:
                      const Center(child: Icon(Icons.broken_image, size: 60)),
                ),
              ),
            ),
            const SizedBox(height: 18),
            const Text('Ingredients',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            ...recipe.ingredients
                .map((e) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Row(
                        children: [
                          coloredDot(),
                          Expanded(child: Text(e)),
                        ],
                      ),
                    ))
                .toList(),
            const SizedBox(height: 22),
            const Text('Steps',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            ...recipe.steps.asMap().entries.map((step) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      coloredDot(),
                      Expanded(
                        child: Text(
                          '${step.key + 1}. ${step.value}',
                          style: const TextStyle(height: 1.3, fontSize: 16),
                        ),
                      ),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }
}

class ProfilePage extends StatefulWidget {
  const ProfilePage({Key? key}) : super(key: key);

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _saveProfile() {
    if (_formKey.currentState?.validate() ?? false) {
      final name = _nameController.text.trim();
      final email = _emailController.text.trim();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Saved profile for $name ($email)')),
      );
      Navigator.of(context).pop(); // Go back after save
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Name'),
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Please enter your name' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(labelText: 'Email'),
                keyboardType: TextInputType.emailAddress,
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Please enter your email';
                  final emailRegex = RegExp(r'^\S+@\S+\.\S+$');
                  if (!emailRegex.hasMatch(v)) return 'Enter a valid email';
                  return null;
                },
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _saveProfile,
                child: const Text('Save'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

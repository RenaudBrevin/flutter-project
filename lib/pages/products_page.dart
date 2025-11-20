import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/products_viewmodel.dart';
import '../models/product.dart';
import '../widgets/pwa_install_widget.dart';
import '../widgets/product_card.dart';
import '../widgets/custom_text_fields.dart';


class ProductsPage extends StatefulWidget {
  const ProductsPage({super.key});

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  final TextEditingController _searchController = TextEditingController();
  List<Product> _filteredProducts = [];
  List<String> _categories = [];
  String? _selectedCategory;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final productsViewModel = context.read<ProductsViewModel>();
      _loadCategories(productsViewModel.products);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    _filterProducts(_searchController.text);
  }

  void _loadCategories(List<Product> products) {
    final categories = <String>{'Tous'};
    for (final product in products) {
      categories.add(product.category);
    }
    setState(() {
      _categories = categories.toList();
      if (_filteredProducts.isEmpty) {
        _filteredProducts = products;
      }
    });
  }

  void _filterProducts(String query) {
    final productsViewModel = context.read<ProductsViewModel>();
    final products = productsViewModel.products;
    
    setState(() {
      _filteredProducts = products.where((product) {
        final matchesSearch = query.isEmpty || 
            product.title.toLowerCase().contains(query.toLowerCase()) ||
            product.description.toLowerCase().contains(query.toLowerCase());
        
        final matchesCategory = _selectedCategory == null || 
            _selectedCategory == 'Tous' ||
            product.category == _selectedCategory;
        
        return matchesSearch && matchesCategory;
      }).toList();
    });
  }

  void _filterByCategory(String? category) {
    setState(() {
      _selectedCategory = category;
    });
    _filterProducts(_searchController.text);
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final crossAxisCount = screenWidth > 600 ? 3 : 2;
    
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 120,
            floating: true,
            pinned: true,
            backgroundColor: Colors.white,
            foregroundColor: Colors.black87,
            elevation: 0,
            flexibleSpace: FlexibleSpaceBar(
              title: const Text(
                'Ma super boutique', 
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.deepPurple,
                ),
              ),
              titlePadding: const EdgeInsets.only(left: 24, bottom: 16),
              background: Container(color: Colors.white),
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(80),
              child: Container(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                decoration: const BoxDecoration(
                  color: Colors.white,
                ),
                child: SearchTextField(
                  controller: _searchController,
                  hintText: 'Trouver un produit...',
                ),
              ),
            ),
          ),
          Consumer<ProductsViewModel>(
            builder: (context, productsViewModel, child) {
              if (productsViewModel.isLoading) {
                return const SliverFillRemaining(
                  child: Center(
                    child: CircularProgressIndicator(color: Colors.deepPurple),
                  ),
                );
              }

              if (productsViewModel.hasError) {
                return SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.error_outline_rounded, 
                          size: 64, 
                          color: Colors.red.shade300),
                        const SizedBox(height: 16),
                        Text(productsViewModel.errorMessage,
                          style: TextStyle(color: Colors.grey[700])),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: () => productsViewModel.loadProducts(),
                          icon: const Icon(Icons.refresh_rounded),
                          label: const Text('Réessayer'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.deepPurple,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }

              final products = _filteredProducts;

              if (products.isEmpty) {
                return SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_off_rounded, size: 64, color: Colors.grey[400]),
                        const SizedBox(height: 16),
                        Text("Oupsss... j'ai rien trouvé !", 
                          style: TextStyle(fontSize: 18, color: Colors.grey[600])),
                      ],
                    ),
                  ),
                );
              }

              if (_categories.isEmpty && productsViewModel.products.isNotEmpty) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  _loadCategories(productsViewModel.products);
                });
              }

              return SliverList(
                delegate: SliverChildListDelegate([
                  if (_categories.isNotEmpty)
                    Container(
                      height: 60,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        itemCount: _categories.length,
                        itemBuilder: (context, index) {
                          final category = _categories[index];
                          final isSelected = _selectedCategory == category ||
                              (_selectedCategory == null && category == 'Tous');
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: FilterChip(
                              label: Text(category),
                              selected: isSelected,
                              onSelected: (selected) {
                                _filterByCategory(selected ? 
                                  (category == 'Tous' ? null : category) : null);
                              },
                              backgroundColor: Colors.white,
                              selectedColor: Colors.deepPurple.shade50,
                              checkmarkColor: Colors.deepPurple,
                              labelStyle: TextStyle(
                                color: isSelected ? Colors.deepPurple : Colors.grey[700],
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                                side: BorderSide(
                                  color: isSelected ? Colors.deepPurple : Colors.grey.shade300,
                                  width: 1,
                                ),
                              ),
                              showCheckmark: false,
                            ),
                          );
                        },
                      ),
                    ),

                    const PWAInstallWidget(),

                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: GridView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      shrinkWrap: true,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        childAspectRatio: 0.7,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                      ),
                      itemCount: products.length,
                      itemBuilder: (context, index) {
                        final product = products[index];
                        return ProductCard(product: product);
                      },
                    ),
                  ),
                ]),
              );
            },
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:kuistpm/models/product.dart';

class DetailPage extends StatelessWidget {
  final Product product;
  bool _isFavorite = false;

  DetailPage({required this.product});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(product.name),
        
        
        actions: [
          IconButton(
            icon: Icon(Icons.favorite, 
            color: product.isFavorite ? Colors.red : Colors.grey),
            tooltip: 'Toggle Favorite',
            onPressed: () {
              product.isFavorite = !product.isFavorite;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(product.isFavorite
                      ? 'Added to favorites'
                      : 'Removed from favorites'),
                  backgroundColor:
                      product.isFavorite ? Colors.red : Colors.grey,
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Image.network(
              product.image,
              width: double.infinity,
              height: 250,
              fit: BoxFit.contain, 
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text( 
                    product.name, 
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  SizedBox(height: 10),
                  Text( "Rating: ${product.rating.toString()}", 
                    style: TextStyle(fontSize: 16,
                    fontWeight: FontWeight.w400, 
                    color: Colors.green)),
                  SizedBox(height: 15),
                  Text('Price: ${product.price}', style: TextStyle(fontSize: 16)),
                  Text(product.description, style: TextStyle(fontSize: 16)),
                  SizedBox(height: 20),
                  Text(
                    'Product Category: ${product.category}',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
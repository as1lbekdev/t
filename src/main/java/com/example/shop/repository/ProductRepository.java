package com.example.shop.repository;

import com.example.shop.entity.Product;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface ProductRepository extends JpaRepository<Product, Long> {
    @Query("SELECT p FROM Product p JOIN FETCH p.category WHERE p.category.id = :categoryId")
    List<Product> findByCategoryId(@Param("categoryId") Long categoryId);

    // ✅ Barcha mahsulotlarni category bilan birga yuklash
    @Query("SELECT p FROM Product p JOIN FETCH p.category")
    List<Product> findAllWithCategory();

    // ✅ Quantity bo'yicha filter bilan
    @Query("SELECT p FROM Product p JOIN FETCH p.category WHERE p.quantity > :quantity")
    List<Product> findByQuantityGreaterThan(@Param("quantity") Integer quantity);
}

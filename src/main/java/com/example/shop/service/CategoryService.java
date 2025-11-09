package com.example.shop.service;

import com.example.shop.dto.request.CategoryRequest;
import com.example.shop.dto.response.CategoryResponse;
import com.example.shop.entity.Category;
import com.example.shop.repository.CategoryRepository;
import jakarta.transaction.Transactional;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.List;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class CategoryService {

    private final CategoryRepository categoryRepo;

    public List<CategoryResponse> getAllCategories() {
        return categoryRepo.findAll().stream()
                .map(cat -> new CategoryResponse(cat.getId(), cat.getName(), cat.getDescription()))
                .collect(Collectors.toList());
    }

    @Transactional
    public CategoryResponse createCategory(CategoryRequest request) {
        Category category = new Category();
        category.setName(request.getName());
        category.setDescription(request.getDescription());
        category.setCreatedAt(LocalDateTime.now());

        Category saved = categoryRepo.save(category);
        return new CategoryResponse(saved.getId(), saved.getName(), saved.getDescription());
    }
}
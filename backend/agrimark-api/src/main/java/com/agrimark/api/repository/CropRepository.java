package com.agrimark.api.repository;

import com.agrimark.api.entity.Crop;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface CropRepository extends JpaRepository<Crop, Long> {

    List<Crop> findByNameContainingIgnoreCaseOrLocationContainingIgnoreCase(
            String name, String location);

    List<Crop> findByLocationContainingIgnoreCaseOrderByPriceAsc(
            String location);

    List<Crop> findAllByOrderByPriceAsc();

    List<Crop> findAllByOrderByPriceDesc();
}

package com.agrimark.api.service;

import com.agrimark.api.entity.Crop;
import com.agrimark.api.exception.ResourceNotFoundException;
import com.agrimark.api.repository.CropRepository;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
public class CropService {

    private final CropRepository cropRepository;

    public CropService(CropRepository cropRepository) {
        this.cropRepository = cropRepository;
    }

    public List<Crop> getCropsByLocation(String location) {
        return cropRepository
                .findByLocationContainingIgnoreCaseOrderByPriceAsc(location);
    }

    public List<Crop> getCropsSortedByPriceAsc() {
        return cropRepository.findAllByOrderByPriceAsc();
    }

    public List<Crop> getCropsSortedByPriceDesc() {
        return cropRepository.findAllByOrderByPriceDesc();
    }

    public List<Crop> searchCrops(String keyword) {
        return cropRepository
                .findByNameContainingIgnoreCaseOrLocationContainingIgnoreCase(
                        keyword, keyword);
    }

    public Crop addCrop(Crop crop) {
        return cropRepository.save(crop);
    }

    public List<Crop> getAllCrops() {
        return cropRepository.findAll();
    }

    public Crop getCropById(Long id) {
        return cropRepository.findById(id)
                .orElseThrow(() ->
                        new ResourceNotFoundException("Crop not found with ID: " + id));
    }

    public Crop updateCrop(Long id, Crop updatedCrop) {
        Crop crop = getCropById(id);

        crop.setName(updatedCrop.getName());
        crop.setQuantity(updatedCrop.getQuantity());
        crop.setUnit(updatedCrop.getUnit());
        crop.setPrice(updatedCrop.getPrice());
        crop.setLocation(updatedCrop.getLocation());
        crop.setDescription(updatedCrop.getDescription());
        crop.setFarmerName(updatedCrop.getFarmerName());

        return cropRepository.save(crop);
    }

    public void deleteCrop(Long id) {
        Crop crop = getCropById(id);
        cropRepository.delete(crop);
    }
}

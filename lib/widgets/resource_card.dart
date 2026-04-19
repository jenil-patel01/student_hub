import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../models/resource_model.dart';
import 'glass_card.dart';

class ResourceCard extends StatelessWidget {
  final ResourceModel resource;

  const ResourceCard({super.key, required this.resource});

  @override
  Widget build(BuildContext context) {
    final isPdf = resource.type.toLowerCase() == 'pdf';
    final icon = isPdf ? Icons.picture_as_pdf_rounded : Icons.link_rounded;
    final badgeColor = isPdf ? AppColors.danger : AppColors.primaryEnd;

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: badgeColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      resource.title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${resource.type} · by ${resource.uploadedBy}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            resource.description,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
          ),
          const SizedBox(height: 10),
          Text(
            resource.fileUrl,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.primaryEnd,
                ),
          ),
        ],
      ),
    );
  }
}

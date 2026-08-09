import 'package:flutter/material.dart';

import 'package:krishinetra/core/theme/app_theme.dart';

/// Static reference info on major Government of India farmer-welfare
/// schemes. This is offline-safe by design — no network call, no Gemini
/// dependency — since it's exactly the kind of information a farmer with
/// patchy connectivity most needs to be able to open reliably.
///
/// Content is deliberately kept to well-established, slow-changing facts
/// (scheme names, what they do, broad eligibility, official portals)
/// rather than figures that shift often (exact subsidy percentages,
/// installment dates) — the "Verify on the official portal" note on each
/// card is intentional, not filler.
class _Scheme {
  const _Scheme({
    required this.name,
    required this.shortName,
    required this.icon,
    required this.summary,
    required this.benefit,
    required this.eligibility,
    required this.portal,
  });

  final String name;
  final String shortName;
  final IconData icon;
  final String summary;
  final String benefit;
  final String eligibility;
  final String portal;
}

const List<_Scheme> _schemes = [
  _Scheme(
    name: 'PM Kisan Samman Nidhi',
    shortName: 'PM-KISAN',
    icon: Icons.currency_rupee_rounded,
    summary:
        'Direct income support paid straight to landholding farmer '
        'families, no loan or repayment involved.',
    benefit:
        '₹6,000 per year, paid in three installments of ₹2,000 each, '
        'directly to the farmer\'s Aadhaar-linked bank account via DBT.',
    eligibility:
        'All landholding farmer families — no minimum land size. '
        'Income-tax payers, government employees, and pensioners drawing '
        '₹10,000+ a month are excluded.',
    portal: 'pmkisan.gov.in',
  ),
  _Scheme(
    name: 'Pradhan Mantri Fasal Bima Yojana',
    shortName: 'PMFBY',
    icon: Icons.shield_rounded,
    summary:
        'Crop insurance against weather and yield loss on notified crops '
        '— the farmer pays only a small, capped share of the premium.',
    benefit:
        'Compensation for crop loss from drought, flood, pests, and other '
        'notified risks. The rest of the premium is subsidized by the '
        'Centre and State.',
    eligibility:
        'All farmers growing notified crops, including tenant farmers and '
        'sharecroppers. Enroll through your bank, insurer, or CSC at the '
        'start of the season.',
    portal: 'pmfby.gov.in',
  ),
  _Scheme(
    name: 'Kisan Credit Card',
    shortName: 'KCC',
    icon: Icons.credit_card_rounded,
    summary:
        'Short-term credit for crop and allied farm needs at a heavily '
        'subsidized effective interest rate.',
    benefit:
        'Loans up to ₹3 lakh at a concessional effective interest rate '
        '(around 4% with prompt repayment, after interest subvention). '
        'Also usable for dairy and fisheries needs.',
    eligibility:
        'Owner-cultivators, tenant farmers, oral lessees, sharecroppers, '
        'and farmer self-help groups. Apply at any participating bank '
        'branch with land records and KYC documents.',
    portal: 'Nearest bank branch, or pmkisan.gov.in for the form',
  ),
  _Scheme(
    name: 'Soil Health Card Scheme',
    shortName: 'Soil Health Card',
    icon: Icons.science_rounded,
    summary:
        'Free, official soil testing that gives crop-wise fertilizer '
        'recommendations — the government\'s own version of what a soil '
        'scan in this app estimates.',
    benefit:
        'A scientific test of your soil\'s key parameters every two '
        'years, with a personalized nutrient and fertilizer-dose '
        'recommendation card.',
    eligibility:
        'Any farmer with cultivable land, no minimum size. Apply with '
        'Aadhaar and land records (khata/khatauni) at a local testing lab '
        'or Common Service Centre.',
    portal: 'soilhealth.dac.gov.in',
  ),
  _Scheme(
    name: 'PM Kisan Maan-Dhan Yojana',
    shortName: 'PM-KMY',
    icon: Icons.elderly_rounded,
    summary: 'A voluntary pension scheme built specifically for small and '
        'marginal farmers\' old age.',
    benefit:
        'A guaranteed pension of ₹3,000 per month after the age of 60, '
        'in exchange for a small monthly contribution during working '
        'years, matched by the government.',
    eligibility:
        'Small and marginal farmers aged 18–40 at enrollment. Enroll at a '
        'Common Service Centre with Aadhaar and a bank passbook.',
    portal: 'maandhan.in',
  ),
  _Scheme(
    name: 'National Agriculture Market',
    shortName: 'e-NAM',
    icon: Icons.storefront_rounded,
    summary:
        'An online mandi platform connecting local APMC markets across '
        'states, so a farmer isn\'t limited to local buyers.',
    benefit:
        'Access to competitive bidding from buyers across India, '
        'reducing dependence on local middlemen and often improving the '
        'price actually realized for a crop.',
    eligibility:
        'Farmers registered with a participating APMC mandi. Ask at your '
        'local mandi office about e-NAM registration.',
    portal: 'enam.gov.in',
  ),
  _Scheme(
    name: 'PM Krishi Sinchayee Yojana',
    shortName: 'PMKSY (incl. PM-KUSUM)',
    icon: Icons.water_drop_rounded,
    summary:
        '"Har Khet Ko Pani" — irrigation infrastructure and micro-'
        'irrigation subsidy, including solar-pump support under PM-KUSUM.',
    benefit:
        'Subsidy support (commonly up to 60% for micro-irrigation like '
        'drip/sprinkler systems) to expand water-use-efficient irrigation '
        'and reduce diesel/electricity dependence.',
    eligibility:
        'Farmers investing in irrigation infrastructure or solar pumps. '
        'Apply through the state agriculture or irrigation department.',
    portal: 'pmksy.gov.in',
  ),
  _Scheme(
    name: 'Minimum Support Price',
    shortName: 'MSP',
    icon: Icons.balance_rounded,
    summary:
        'A guaranteed floor price at which the government procures major '
        'crops, protecting farmers from distress selling at low market '
        'prices.',
    benefit:
        'Government procurement (via FCI and state agencies) of major '
        'notified crops at a fixed minimum price, announced each season.',
    eligibility:
        'Farmers growing MSP-notified crops. Sell through official '
        'procurement centers during the announced procurement window.',
    portal: 'Local procurement centre / state agriculture department',
  ),
];

class SchemesScreen extends StatelessWidget {
  const SchemesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Schemes & Policies', style: textTheme.headlineSmall),
              const SizedBox(height: 4),
              Text(
                'Major central government schemes for farmers — what '
                'each one gives you, who qualifies, and where to apply.',
                style: textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.md),
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: AppColors.accent.withOpacity(0.10),
                  borderRadius: AppRadii.chipRadius,
                  border: Border.all(color: AppColors.accent.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.info_outline_rounded,
                      size: 18,
                      color: AppColors.accent,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        'Amounts and rules can change — always verify current '
                        'details on the official portal before applying.',
                        style: textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              ..._schemes.map(
                (scheme) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: _SchemeCard(scheme: scheme),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SchemeCard extends StatelessWidget {
  const _SchemeCard({required this.scheme});

  final _Scheme scheme;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadii.cardRadius,
        border: Border.all(color: AppColors.outline.withOpacity(0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(AppRadii.chip),
                ),
                child: Icon(scheme.icon, color: AppColors.primary),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(scheme.shortName, style: textTheme.titleMedium),
                    Text(
                      scheme.name,
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(scheme.summary, style: textTheme.bodyMedium?.copyWith(height: 1.4)),
          const SizedBox(height: AppSpacing.sm),
          const Divider(height: 1),
          const SizedBox(height: AppSpacing.sm),
          _InfoRow(label: 'Benefit', value: scheme.benefit),
          const SizedBox(height: AppSpacing.xs),
          _InfoRow(label: 'Eligibility', value: scheme.eligibility),
          const SizedBox(height: AppSpacing.xs),
          _InfoRow(label: 'Apply at', value: scheme.portal, isLink: true),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
    this.isLink = false,
  });

  final String label;
  final String value;
  final bool isLink;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: textTheme.labelSmall?.copyWith(
            color: AppColors.secondary,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: textTheme.bodySmall?.copyWith(
            height: 1.4,
            color: isLink ? AppColors.primary : AppColors.textPrimary,
            fontWeight: isLink ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ],
    );
  }
}

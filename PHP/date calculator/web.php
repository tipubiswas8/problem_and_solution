<?php

use Illuminate\Support\Facades\Route;
use Carbon\Carbon;
use Carbon\CarbonInterval;



Route::get('/', function () {
    // Method 1: Basic (same as your result)
    $start = Carbon::parse('2010-04-22');
    $end   = Carbon::parse('2026-01-25');
    $diff = $start->diff($end);
    echo $diff->y . " Years, " . $diff->m . " Months, and " . $diff->d . " Days";
    echo "<br>";
    // Output: 15 Years, 9 Months, and 3 Days


    // Method 2: Using Carbon's built-in methods
    $start = Carbon::parse('2010-04-22');
    $end   = Carbon::parse('2026-01-25');
    $years  = $start->diffInYears($end);
    $months = $start->copy()->addYears($years)->diffInMonths($end);
    $days   = $start->copy()->addYears($years)->addMonths($months)->diffInDays($end);
    echo "{$years} Years, {$months} Months, and {$days} Days";
    echo "<br>";
    // Output: 15.761643835616 Years, 9.0967741935484 Months, and 3 Days


    // Method 3: Using CarbonInterval (cleanest)
    $start = Carbon::parse('2010-04-22');
    $end   = Carbon::parse('2026-01-25');
    $interval = CarbonInterval::make($start->diff($end));
    echo $interval->y . " Years, " . $interval->m . " Months, and " . $interval->d . " Days";
    echo "<br>";
    // Output: 15 Years, 9 Months, and 3 Days


    // Method 4: As a reusable function
    function dateDifference(string $start, string $end): string
    {
        $diff = Carbon::parse($start)->diff(Carbon::parse($end));

        return "{$diff->y} Years, {$diff->m} Months, and {$diff->d} Days";
    }

    // Usage
    echo dateDifference('2010-04-22', '2026-01-25');
    echo "<br>";
    // Output: 15 Years, 9 Months, and 3 Days

    // Method 5: Carbon Extra Useful Methods
    $start = Carbon::parse('2010-04-22');
    $end   = Carbon::parse('2026-01-25');

    $fy = $start->diffInYears($end);        // 15  (total full years)
    $fm = $start->diffInMonths($end);       // 189 (total full months)
    $fw = $start->diffInWeeks($end);        // 822 (total full weeks)
    $td = $start->diffInDays($end);         // 5757 (total days)
    $beforeYear = $start->diffForHumans($end);      // "15 years before"

    echo "full years {$fy}, full months {$fm}, full weeks {$fw}, total days {$td}, {$beforeYear}.";
});

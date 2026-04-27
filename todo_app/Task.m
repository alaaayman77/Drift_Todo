//
//  Task.m
//  todo_app
//
//  Created by Alaa Ayman on 27/04/2026.
//

#import <Foundation/Foundation.h>
#import "Task.h"

@implementation Task
- (instancetype)initWithTitle:(NSString *)title
                         desc:(NSString *)desc
                     priority:(NSInteger)priority
                       status:(NSInteger)status {
    self = [super init];
    if (self) {
        _taskId    = [[NSUUID UUID] UUIDString];
        _title     = title;
        _desc      = desc;
        _priority  = priority;
        _status    = status;
        _createdAt = [NSDate date];
    }
    return self;
}

- (NSDictionary *)toDictionary {
    return @{
        @"taskId":    self.taskId   ?: @"",
        @"title":     self.title    ?: @"",
        @"desc":      self.desc     ?: @"",
        @"priority":  @(self.priority),
        @"status":    @(self.status),
        @"createdAt": self.createdAt ?: [NSDate date]
    };
}

+ (Task *)fromDictionary:(NSDictionary *)dict {
    NSInteger priority = [dict[@"priority"] integerValue];
    NSInteger status   = [dict[@"status"]   integerValue];
    Task *t = [[Task alloc] initWithTitle:dict[@"title"]
                                     desc:dict[@"desc"]
                                 priority:priority
                                   status:status];
    t.taskId    = dict[@"taskId"] ?: [[NSUUID UUID] UUIDString]; 
    t.createdAt = dict[@"createdAt"] ?: [NSDate date];
    return t;
}
@end
